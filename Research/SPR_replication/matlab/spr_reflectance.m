function [R,r] = spr_reflectance(theta,na,d,c,method)
% p-polarized reflectance. d = [BTO nm, Ag nm, BP count].
% Supplement Eq. S3-S7 and S8-S10, gamma = sqrt(epsilon-p^2)/epsilon.
% exp(-i*omega*t) convention: passive indices have positive imaginary part.
if nargin<5, method='recursive'; end
shape=size(theta); p=c.nPrism*sind(theta(:).');
n=[c.nPrism c.nBTO c.nAg c.nBP na].'; ep=n.^2;
q=sqrt(bsxfun(@minus,ep,p.^2)+0i); q(imag(q)<0)=-q(imag(q)<0);
g=bsxfun(@rdivide,q,ep); thick=[d(1),d(2),d(3)*c.dBP];
if strcmpi(method,'matrix')
    a=ones(size(p)); b=zeros(size(p)); e=b; f=a;
    for j=2:4
        delta=2*pi/c.lambda*thick(j-1)*q(j,:); co=cos(delta); si=-1i*sin(delta);
        u=a.*co+b.*si.*g(j,:); v=a.*si./g(j,:)+b.*co;
        w=e.*co+f.*si.*g(j,:); x=e.*si./g(j,:)+f.*co;
        a=u; b=v; e=w; f=x;
    end
    A=a+b.*g(5,:); B=e+f.*g(5,:);
    r=(A.*g(1,:)-B)./(A.*g(1,:)+B);
else
    r=(g(4,:)-g(5,:))./(g(4,:)+g(5,:));
    for j=3:-1:1
        a=(g(j,:)-g(j+1,:))./(g(j,:)+g(j+1,:));
        b=r.*exp(2i*2*pi/c.lambda*thick(j)*q(j+1,:));
        r=(a+b)./(1+a.*b);
    end
end
r=reshape(r,shape); R=abs(r).^2;
end
