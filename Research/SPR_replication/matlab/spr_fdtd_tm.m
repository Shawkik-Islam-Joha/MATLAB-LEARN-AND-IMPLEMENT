function [R,info] = spr_fdtd_tm(theta,na,d,c,opt)
% Independent Fourier-reduced time-domain Yee/ADE solver (experimental).
% Infinite planar stack: retain exp(i*kx*x), discretize normal z only.
% This is NOT the original 2-D Lumerical/PML implementation. No TMM used.
% Time units: nm/c, H scaled by vacuum impedance. One frequency at 633 nm.
% Run convergence checks in dz, time, padding and absorber before using results.
if nargin<5, opt=struct(); end
if ~isfield(opt,'dz'), opt.dz=.53; end % coarse exploratory mesh; use .20 or finer for convergence
if ~isfield(opt,'time_fs'), opt.time_fs=1000; end
if ~isfield(opt,'prism_nm'), opt.prism_nm=900; end
if ~isfield(opt,'analyte_nm'), opt.analyte_nm=1600; end
if ~isfield(opt,'absorber_nm'), opt.absorber_nm=500; end
h=opt.dz; k0=2*pi/c.lambda; kx=k0*c.nPrism*sind(theta); light=299.792458; % nm/fs
% Staggered electric/magnetic grids; interfaces are staircased to grid.
D=[d(1),d(2),d(3)*c.dBP]; edges=[0,cumsum(D)]; z=(-ceil(opt.prism_nm/h):ceil((edges(end)+opt.analyte_nm)/h))*h; zh=(z(1:end-1)+z(2:end))/2;
[exinf,sx,wx,gx]=material(z,edges,na,c,k0); [ezinf,sz,wz,gz]=material(zh,edges,na,c,k0);
% Matched graded electric/magnetic damping (sponge, not a coordinate-stretched PML).
ax=absorb(z,z(1),z(end),opt.absorber_nm); az=absorb(zh,z(1),z(end),opt.absorber_nm);
% CFL for Fourier transverse derivative plus Drude plasma-frequency bound.
dt=.8/sqrt(1/h^2+(kx/2)^2+max([wx,wz])/4); nsteps=ceil(opt.time_fs*light/dt); dt=opt.time_fs*light/nsteps;
% Trapezoidal damping, explicit leapfrog Drude auxiliary current.
ux=dt*(sx./exinf+ax)/2; uz=dt*(sz./ezinf+az)/2; uh=dt*az/2;
Cx=(1-ux)./(1+ux); Dx=dt./(exinf.*(1+ux)); Cz=(1-uz)./(1+uz); Dz=dt./(ezinf.*(1+uz)); Ch=(1-uh)./(1+uh); Dh=dt./(1+uh);
Ajx=(1-gx*dt/2)./(1+gx*dt/2); Bjx=dt*wx./(1+gx*dt/2); Ajz=(1-gz*dt/2)./(1+gz*dt/2); Bjz=dt*wz./(1+gz*dt/2);
Ex=complex(zeros(size(z))); Ez=complex(zeros(size(zh))); Hy=Ez; Jx=Ex; Jz=Ez;
% Total-field/scattered-field boundary in the homogeneous prism.
[~,s]=min(abs(z+220)); [~,mon]=min(abs(zh+280));
assert(mon<s-1 && z(s)<0 && z(s)>z(1)+opt.absorber_nm && zh(mon)>z(1)+opt.absorber_nm,'Increase prism padding or reduce absorber width.');
omegaD=2*sin(k0*dt/2)/dt; arg=h/2*sqrt(complex((c.nPrism*omegaD)^2-kx^2)); kz=2/h*asin(arg);
if abs(imag(kz))>1e-10, error('Incident wave is evanescent on this discrete grid. Refine dz.'); end
exAmp=2*sin(kz*h/2)/(h*omegaD*c.nPrism^2);
phaseE=1; phaseH=exp(-1i*kz*h/2-1i*k0*dt/2); phstep=exp(-1i*k0*dt);
ramp=20*2*pi/k0; start=0.75*nsteps; acc=0; wsum=0; zmon=zh(mon)-z(s);
for it=1:nsteps
    time=(it-1)*dt; w=sin(pi/2*min(1,time/ramp))^2; wh=sin(pi/2*min(1,(time+dt/2)/ramp))^2;
    Hy=Ch.*Hy+Dh.*(-diff(Ex)/h+1i*kx*Ez);
    Hy(s-1)=Hy(s-1)+Dh(s-1)/h*exAmp*w*phaseE;
    Jx=Ajx.*Jx+Bjx.*Ex; Jz=Ajz.*Jz+Bjz.*Ez;
    Ex(2:end-1)=Cx(2:end-1).*Ex(2:end-1)+Dx(2:end-1).*(-diff(Hy)/h-Jx(2:end-1));
    Ex(s)=Ex(s)+Dx(s)/h*wh*phaseH;
    Ez=Cz.*Ez+Dz.*(1i*kx*Hy-Jz);
    if it>start
        win=sin(pi*(it-start)/(nsteps-start))^2;
        acc=acc+win*Hy(mon)*conj(phaseE*exp(-1i*k0*dt/2)); wsum=wsum+win;
    end
    phaseE=phaseE*phstep; phaseH=phaseH*phstep;
end
r=acc/wsum*exp(1i*kz*zmon); R=abs(r)^2; % same prism medium, incident H amplitude 1
info=struct('theta_deg',theta,'RI',na,'dz_nm',h,'steps',nsteps,'time_fs',opt.time_fs,'normal_k',kz,'complex_r',r,'monitor_z_nm',zh(mon));
end
function [ep,sigma,wp2,gamma]=material(z,edges,na,c,k0)
ep=c.nPrism^2*ones(size(z)); sigma=zeros(size(z)); wp2=sigma; gamma=sigma;
i=z>=edges(1)&z<edges(2); ep(i)=c.nBTO^2;
i=z>=edges(2)&z<edges(3); ea=c.nAg^2; einf=1; ga=k0*imag(ea)/(einf-real(ea)); ep(i)=einf; gamma(i)=ga; wp2(i)=(einf-real(ea))*(k0^2+ga^2);
i=z>=edges(3)&z<edges(4); eb=c.nBP^2; ep(i)=real(eb); sigma(i)=k0*imag(eb);
i=z>=edges(4); ep(i)=na^2;
end
function a=absorb(z,l,r,width)
u=max(0,max((l+width-z)/width,(z-r+width)/width)); a=.12*u.^3;
end
