function m = spr_metrics(na,d,c)
% Pick deepest interior local minimum above critical angle; no grazing endpoint.
% FWHM is the width at half dip depth relative to unit reflectance.
t=c.theta(:); r=spr_reflectance(t,na,d,c);
m=struct('angle',NaN,'rmin',NaN,'width',NaN,'left',NaN,'right',NaN,'half',NaN);
if na>=c.nPrism, return; end
critical=asind(na/c.nPrism);
k=find(r(2:end-1)<r(1:end-2) & r(2:end-1)<r(3:end) & t(2:end-1)>critical)+1;
if isempty(k), return; end
[~,j]=min(r(k)); k=k(j);
[m.angle,m.rmin]=fminbnd(@(x)spr_reflectance(x,na,d,c),t(k-1),t(k+1),optimset('TolX',1e-10));
m.half=(1+m.rmin)/2;
l=find(r(1:k)>=m.half,1,'last'); u=find(r(k:end)>=m.half,1,'first');
if ~isempty(l) && l<k
    m.left=fzero(@(x)spr_reflectance(x,na,d,c)-m.half,[t(l),t(l+1)]);
end
if ~isempty(u) && u>1
    u=u+k-1; m.right=fzero(@(x)spr_reflectance(x,na,d,c)-m.half,[t(u-1),t(u)]);
end
m.width=m.right-m.left;
end
