"""Independent Python evaluation of the MATLAB equations; generates preview figures.
Run with numpy, scipy, matplotlib. No paper curves digitized or fitted.
"""
from pathlib import Path
import numpy as np
from scipy.optimize import minimize_scalar, brentq
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon, Rectangle, FancyArrowPatch
from matplotlib.colors import Normalize, ListedColormap
from matplotlib.cm import ScalarMappable
import csv
P=Path(__file__).resolve().parent; F=P/'figures'; D=P/'data'; F.mkdir(exist_ok=True); D.mkdir(exist_ok=True)
N0=1.5151; L=633.; OPT=(35,50,5); RI=(1.36,1.401); T=np.arange(45,90,.002); X=np.arange(60,90,.01)
blue='#1933ce'; red='#dc2525'; green='#167a2b'; purple='#8a2086'
plt.rcParams.update({'font.size':10,'axes.linewidth':.9,'xtick.direction':'in','ytick.direction':'in','lines.linewidth':1.4,'savefig.dpi':300})
def qg(t,na):
    n=np.array([N0,2.4042,.0563+4.276j,3.5+.01j,na]); ep=n**2; p=N0*np.sin(np.deg2rad(np.atleast_1d(t))); q=np.sqrt(ep[:,None]-p**2+0j); q=np.where(q.imag<0,-q,q); return q,q/ep[:,None]
def reflect(t,na,d,method='recursive'):
    q,g=qg(t,na); thick=np.array(d)*[1,1,.53]
    if method=='matrix':
        a=np.ones(q.shape[1],complex); b=np.zeros_like(a); e=b.copy(); f=a.copy()
        for j in range(1,4):
            de=2*np.pi/L*thick[j-1]*q[j]; co=np.cos(de); si=-1j*np.sin(de)
            a,b,e,f=a*co+b*si*g[j],a*si/g[j]+b*co,e*co+f*si*g[j],e*si/g[j]+f*co
        A=a+b*g[-1]; B=e+f*g[-1]; r=(A*g[0]-B)/(A*g[0]+B)
    else:
        r=(g[-2]-g[-1])/(g[-2]+g[-1])
        for j in (2,1,0):
            a=(g[j]-g[j+1])/(g[j]+g[j+1]); b=r*np.exp(2j*2*np.pi/L*q[j+1]*thick[j]); r=(a+b)/(1+a*b)
    res=abs(r)**2; return float(res[0]) if np.ndim(t)==0 else res

def metrics(na,d):
    r=reflect(T,na,d); k=np.where((r[1:-1]<r[:-2])&(r[1:-1]<r[2:])&(T[1:-1]>np.degrees(np.arcsin(na/N0))))[0]+1
    if len(k)==0:return np.full(3,np.nan)
    k=k[np.argmin(r[k])]; o=minimize_scalar(lambda t:reflect(t,na,d),bounds=(T[k-1],T[k+1]),method='bounded',options={'xatol':1e-11}); a,m=o.x,o.fun; h=(1+m)/2
    l=np.where(r[:k+1]>=h)[0]; u=np.where(r[k:]>=h)[0]; left=brentq(lambda t:reflect(t,na,d)-h,T[l[-1]],T[l[-1]+1]) if len(l) else np.nan; j=k+u[0] if len(u) else None; right=brentq(lambda t:reflect(t,na,d)-h,T[j-1],T[j]) if j is not None else np.nan
    return np.array([a,m,right-left])
def pair(ri,d):
    a,b=metrics(ri[0],d),metrics(ri[1],d); shift=b[0]-a[0]; s=shift/(ri[1]-ri[0]); return np.array([a[0],b[0],a[1],b[1],a[2],b[2],s,s/b[2],shift/b[2]])
def csvout(name,header,rows):
    with (D/name).open('w',newline='') as f: w=csv.writer(f); w.writerow(header); w.writerows(rows)
def save(fig,name):
    fig.savefig(F/(name+'.png'),bbox_inches='tight',facecolor='white'); fig.savefig(F/(name+'.svg'),bbox_inches='tight',facecolor='white'); plt.close(fig)
def style(ax,xlim=(60,90)):
    ax.set(xlim=xlim,ylim=(0,1.02),xlabel='Angle of incidence (degree)',ylabel='Reflectance (a.u.)'); ax.tick_params(top=True,right=True); ax.minorticks_on()
def pairplot(ax,ri,d,healthy=False):
    for n,c,l in zip(ri,[blue,red],['Healthy','Cancerous'] if healthy else [f'$n_a$ = {n:.3f}' for n in ri]): ax.plot(X,reflect(X,n,d),c=c,label=l)
    style(ax,(65,90) if healthy else (60,90)); ax.legend(loc='lower right',fontsize=8,frameon=False)
head=['BTO_nm','Ag_nm','BP_layers','Angle_low','Angle_high','Rmin_low','Rmin_high','FWHM_low','FWHM_high','Sensitivity','QF','DA']
# Figure 1
fig,ax=plt.subplots(figsize=(9,5)); ax.set(xlim=(0,10),ylim=(0,6)); ax.axis('off'); ax.set_aspect('equal')
ax.add_patch(Polygon([[2.5,2.8],[6.5,2.8],[4.5,.4]],fc='#f8d85b',ec='#9b853b'))
for a,b,color,label in zip([2.8,3.04,3.25,3.43],[3.04,3.25,3.43,4.55],['#8de5d0','#b4b9c1','#3784b1','#d2e9f4'],['BaTiO$_3$ (35 nm)','Ag (50 nm)','BP (5 layers)','Sensing medium']):
    ax.add_patch(Rectangle((2.5,a),4,b-a,fc=color,ec='#667987')); ax.text(6.62,(a+b)/2,label,va='center',fontsize=9)
ax.text(4.5,1.55,'BK7 prism',ha='center',weight='bold'); ax.plot([4.5,4.5],[1.7,2.8],'k:'); ax.text(4.02,2.22,r'$\theta$')
for a,b in [((.9,.65),(4.5,2.8)),((4.5,2.8),(8.1,.65))]:ax.add_patch(FancyArrowPatch(a,b,arrowstyle='-|>',mutation_scale=17,lw=2.4,color=red))
ax.text(.35,.34,'Plane-wave source');ax.text(7.7,.34,'Detector');ax.text(1.65,1.45,'Incident light',rotation=31);ax.text(6.7,1.55,'Reflected light',rotation=-31)
for j in range(5):
    x=2.85+j*.78; ax.plot([x-.13,x,x+.13],[3.77,3.48,3.77],c='#b33340',lw=2);ax.plot(x+.1,4.02+.15*(j%2),'o',c='#697482',ms=5)
for x,direction,label in [(3,-1,'Inlet'),(6,1,'Outlet')]:
    ax.annotate('',(x,4.82+direction*.3),(x,4.82-direction*.3),arrowprops={'arrowstyle':'->','color':'#168249','lw':1.7}); ax.text(x,5.27,label,ha='center')
ax.text(4.5,5.75,'Kretschmann SPR biosensor  |  633 nm, TM polarization',ha='center',weight='bold')
ins=fig.add_axes([.77,.66,.19,.2]);ins.plot(X,reflect(X,RI[0],OPT),c=blue);ins.plot(X,reflect(X,RI[1],OPT),c=red);ins.set(xlim=(65,90),ylim=(0,1),xlabel='Angle (deg)',ylabel='R');ins.tick_params(labelsize=7);ins.set_title('Simulated SPR',fontsize=8)
save(fig,'Fig01_Schematic')
# Figure 2
fig,axs=plt.subplots(2,2,figsize=(8,6.5),layout='constrained'); configs=[(0,40,0),(10,40,0),(10,40,1)]; labels=['Ag','BaTiO$_3$/Ag','BaTiO$_3$/Ag/BP']; v=np.array([pair(RI,d) for d in configs])
for j,ax in enumerate(axs.flat[:3]): pairplot(ax,RI,configs[j]);ax.set_title(f'({chr(97+j)}) {labels[j]}');ax.text(.05,.22,f'Ag = 40 nm\nBaTiO$_3$ = {configs[j][0]} nm\nBP = {configs[j][2]} L',transform=ax.transAxes,fontsize=8)
ax=axs.flat[3]; other=ax.twinx(); x=np.arange(3);ax.bar(x-.17,v[:,6],.32,color=green,label='Sensitivity');other.bar(x+.17,v[:,7],.32,color=purple,label='QF');ax.set(xticks=x,xticklabels=labels,ylabel='Sensitivity (deg/RIU)',ylim=(140,175));other.set(ylabel='QF (RIU$^{-1}$)',ylim=(45,66));ax.tick_params(axis='y',colors=green);other.tick_params(axis='y',colors=purple);ax.tick_params(axis='x',labelrotation=15);ax.set_title('(d) Performance');ax.legend([ax.patches[0],other.patches[0]],['Sensitivity','QF'],loc='upper left',fontsize=8,frameon=False)
for i,(s,q) in enumerate(v[:,[6,7]]):ax.text(i-.17,s+.4,f'{s:.1f}',ha='center',fontsize=8,color=green);other.text(i+.17,q+.25,f'{q:.1f}',ha='center',fontsize=8,color=purple)
save(fig,'Fig02_Configurations');csvout('Fig02_metrics.csv',head,[list(d)+list(w) for d,w in zip(configs,v)])
# Figure 3
fig,axs=plt.subplots(2,2,figsize=(8.6,6.7),layout='constrained');axs.flat[3].axis('off')
for j,(xs,base,col,xlabel,target) in enumerate([(range(35,66,5),(10,40,1),1,'Ag thickness (nm)',50),(range(5,41,5),(10,50,1),0,'BaTiO$_3$ thickness (nm)',35),(range(1,7),(35,50,1),2,'Number of BP layers',5)]):
    configs=[]
    for x in xs: d=list(base);d[col]=x;configs.append(d)
    v=np.array([pair(RI,d) for d in configs]);ax=axs.flat[j];other=ax.twinx();c=red if j==0 else purple; k=3 if j==0 else 7
    a,=ax.plot(xs,v[:,6],'-o',c=green,label='Sensitivity',ms=4);b,=other.plot(xs,v[:,k],'-s',c=c,ms=4,label='Minimum reflectance' if j==0 else 'Quality factor');ax.plot(target,v[list(xs).index(target),6],'*',ms=12,mec='#78620b',mfc='#ffe359');ax.set(xlabel=xlabel,ylabel='Sensitivity (deg/RIU)',title=f'({chr(97+j)})');other.set_ylabel('Minimum reflectance' if j==0 else 'QF (RIU$^{-1}$)',color=c);other.tick_params(axis='y',colors=c);ax.legend([a,b],[a.get_label(),b.get_label()],fontsize=8,loc='best',frameon=False);csvout(f'Fig03_sweep{j+1}.csv',head,[d+list(w) for d,w in zip(configs,v)])
save(fig,'Fig03_Optimization')
# Figure 4
ns=np.linspace(1.335,1.405,8); ang=np.array([metrics(n,OPT)[0] for n in ns]);fit=np.polyval(np.polyfit(ns,ang,1),ns);r2=1-np.sum((ang-fit)**2)/np.sum((ang-ang.mean())**2);se=np.sqrt(np.sum((ang-fit)**2)/(len(ns)-2)); cmap=ListedColormap(plt.cm.jet(np.linspace(0,1,len(ns))))
fig,axs=plt.subplots(1,2,figsize=(8.4,3.6),layout='constrained');ax=axs[0]
for j,n in enumerate(ns):ax.plot(X,reflect(X,n,OPT),c=cmap(j));style(ax)
fig.colorbar(ScalarMappable(norm=Normalize(ns[0],ns[-1]),cmap=cmap),ax=ax,label='Analyte RI');ax.set_title('(a) RI response');ax=axs[1];ax.errorbar(ns,ang,yerr=se,fmt='o',color=blue,label='Angle ± residual SE',ms=4,capsize=2);ax.plot(ns,fit,c=red,label='Linear fit');ax.set(xlabel='Refractive index (RIU)',ylabel='Resonance angle (degree)',title='(b) Linear fit');ax.tick_params(axis='x',rotation=35);ax.legend(fontsize=8,frameon=False,loc='upper left');ax.text(.97,.08,f'$R^2$ = {r2:.4f}\nSE = {se:.2f}°',ha='right',transform=ax.transAxes);save(fig,'Fig04_RI_Linearity');csvout('Fig04_regression.csv',['RI','Angle_deg','Fit_deg'],zip(ns,ang,fit))
# Figure 5
na=1.36; theta=metrics(na,OPT)[0];p=N0*np.sin(np.deg2rad(theta));k0=2*np.pi/L;n=np.array([2.4042,.0563+4.276j,3.5+.01j,na]);ep=n*n;q=np.sqrt(ep-p*p+0j);q=np.where(q.imag<0,-q,q);g=q/ep; thick=np.array(OPT)*[1,1,.53];edges=np.r_[0,np.cumsum(thick)];state=np.array([1,g[-1]]);z=[];E=[];H=[]
for j in [2,1,0]:
    x=np.linspace(0,thick[j],max(2,int(np.ceil(thick[j]/.05))+1));de=k0*q[j]*(thick[j]-x);hy=np.cos(de)*state[0]-1j*np.sin(de)*state[1]/g[j];ex=-1j*g[j]*np.sin(de)*state[0]+np.cos(de)*state[1];ez=-p/ep[j]*hy;z.insert(0,edges[j]+x);E.insert(0,np.sqrt(abs(ex)**2+abs(ez)**2));H.insert(0,abs(hy));state=np.array([hy[0],ex[0]])
x=np.linspace(0,350-edges[-1],1500);hy=np.exp(1j*k0*q[-1]*x);ex=g[-1]*hy;ez=-p/ep[-1]*hy;z.append(edges[-1]+x);E.append(np.sqrt(abs(ex)**2+abs(ez)**2));H.append(abs(hy));z=np.concatenate(z);E=np.concatenate(E);H=np.concatenate(H);E/=E.max();H/=H.max();pd=1/(k0*q[-1].imag)
fig,ax=plt.subplots(figsize=(6.1,4.2),layout='constrained')
for l,u,c in zip(edges,np.r_[edges[1:],350],['#c8f5f3','#f3def4','#adbce6','#fffbc4']):ax.axvspan(l,u,color=c,zorder=0)
ax.plot(z,E,c='#405ac2');ax.annotate('',(edges[-1]+pd,1/np.e),(edges[-1],1/np.e),arrowprops={'arrowstyle':'<->','color':'k'});ax.axvline(edges[-1]+pd,ls=':',c='gray');ax.text(edges[-1]+pd/2,.30,f'PD = {pd:.1f} nm',ha='center');ax.text(17,.78,'BaTiO$_3$',rotation=90,ha='center');ax.text(60,.78,'Ag',rotation=90,ha='center');ax.text(92,.88,'BP');ax.text(210,.82,'Sensing medium',ha='center');ax.set(xlim=(0,350),ylim=(0,1.04),xlabel='Distance from prism (nm)',ylabel='Normalized electric field |E| (a.u.)',title=f'RI = {na:.3f}, resonance = {theta:.3f}°');save(fig,'Fig05_Field');csvout('Fig05_field.csv',['z_nm','E_normalized','H_normalized'],zip(z,E,H))
# Figure 6
cells=['Basal','HeLa','Jurkat','PC-12','MDA-MB-231','MCF-7'];pairs=[(1.360,1.380),(1.368,1.392),(1.376,1.390),(1.381,1.395),(1.385,1.399),(1.387,1.401)];pub=np.array([[208.50,2.01,2.07,103.73,.0733],[258.75,2.67,2.33,96.91,.1945],[272.14,2.49,1.53,109.29,.1626],[321.43,3.03,1.49,106.08,.2613],[383.57,3.84,1.40,99.89,.4245],[417.86,4.26,1.37,98.09,.5784]])
fig,axs=plt.subplots(3,2,figsize=(8,9.1),layout='constrained');rows=[]
for j,(name,ri,ax) in enumerate(zip(cells,pairs,axs.flat)):
    w=pair(ri,OPT);sim=w[[6,5,8,7,3]];pairplot(ax,ri,OPT,True);ax.set_title(f'({chr(97+j)}) {name}');ax.text(.045,.76,f'S = {w[6]:.2f}°/RIU\nQF = {w[7]:.2f} RIU$^{{-1}}$\nDA = {w[8]:.2f}\nRI = {ri[0]:.3f} / {ri[1]:.3f}',transform=ax.transAxes,fontsize=8,va='top');row=[name,*ri];
    for a,b in zip(sim,pub[j]):row.extend([a,b,100*(a-b)/b])
    rows.append(row)
save(fig,'Fig06_Cancer_Cells');csvout('Table02_comparison.csv',['Cell','Healthy_RI','Cancerous_RI']+[f'{m}_{s}' for m in ['S','FWHM','DA','QF','Rmin'] for s in ['sim','paper','error_pct']],rows)
R=reflect(X,RI[1],OPT);RM=reflect(X,RI[1],OPT,'matrix');err=np.max(abs(R-RM));assert err<1e-10 and np.all((R>=0)&(R<=1+1e-9));w=pair(RI,OPT)
(D/'summary.txt').write_text(f'Optimized test pair: {w}\nR2: {r2:.8f}\nResidual SE: {se:.6f} deg\nField RI: {na:.3f}\nField theta: {theta:.6f} deg\nAmplitude PD: {pd:.6f} nm\nIntensity PD: {pd/2:.6f} nm\nMaximum matrix/recursive disagreement: {err:.3g}\n')
print((D/'summary.txt').read_text());print('Table2 sensitivities:',[round(r[3],3) for r in rows])
