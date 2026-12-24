function [z,E,H,PD,PDint,theta] = spr_field(na,d,c)
% Reconstruct H_y, tangential E_x and normal E_z from the TMM state.
% E scaled by vacuum impedance. Output E is normalized |E|, not |E|^2.
if isempty(c.fieldAngle), m=spr_metrics(na,d,c); theta=m.angle; else, theta=c.fieldAngle; end
p=c.nPrism*sind(theta); k0=2*pi/c.lambda;
n=[c.nBTO c.nAg c.nBP na]; ep=n.^2;
q=sqrt(ep-p^2+0i); q(imag(q)<0)=-q(imag(q)<0); g=q./ep;
D=[d(1) d(2) d(3)*c.dBP]; edges=[0 cumsum(D)];
% Set transmitted H amplitude to 1. Back-propagate to each interface.
state=[1;g(4)]; z=[]; E=[]; H=[];
for j=3:-1:1
    x=linspace(0,D(j),max(2,ceil(D(j)/0.05)+1)); delta=k0*q(j)*(D(j)-x);
    hy=cos(delta)*state(1)-1i*sin(delta)*state(2)/g(j);
    ex=-1i*g(j)*sin(delta)*state(1)+cos(delta)*state(2);
    ez=-p/ep(j)*hy;
    z=[edges(j)+x,z]; E=[sqrt(abs(ex).^2+abs(ez).^2),E]; H=[abs(hy),H]; %#ok<AGROW>
    state=[hy(1);ex(1)];
end
x=linspace(0,max(350-edges(end),0),1500); hy=exp(1i*k0*q(4)*x);
ex=g(4)*hy; ez=-p/ep(4)*hy;
z=[z,edges(end)+x]; E=[E,sqrt(abs(ex).^2+abs(ez).^2)]; H=[H,abs(hy)];
E=E/max(E); H=H/max(H); PD=1/(k0*imag(q(4))); PDint=PD/2;
end
