function run_all(outDir)
% RUN_ALL generates all six main-paper figures plus numerical CSV files.
% MATLAB R2020a+; base MATLAB only. Run from this folder or add it to path.
if nargin<1, outDir=fullfile(fileparts(fileparts(mfilename('fullpath'))),'MATLAB_output'); end
if ~exist(outDir,'dir'), mkdir(outDir); end
c=spr_config(); t=60:0.01:89.99; ri=c.testRI; opt=c.opt;
blue=[0 .15 .9]; red=[.9 .08 .08]; green=[0 .48 .16]; purple=[.56 0 .48];
set(groot,'defaultAxesFontName','Arial','defaultAxesFontSize',11,'defaultLineLineWidth',1.35);
% Figure 1: schematic, with a simulated spectrum inset.
f=newfig(1,900,560); ax=axes(f,'Position',[.03 .07 .94 .87]); hold(ax,'on'); axis(ax,'equal'); axis(ax,[0 10 0 6]); axis(ax,'off');
patch(ax,[2.6 6.5 4.55],[2.9 2.9 .45],[1 .84 .24],'EdgeColor',[.45 .35 .08]);
cols={[.36 .86 .75],[.67 .70 .74],[.17 .50 .74],[.73 .88 .96]};
y=[2.9 3.12 3.32 3.48 4.55]; names={'BaTiO_3 (35 nm)','Ag (50 nm)','BP (5 layers)','Sensing medium'};
for j=1:4
    patch(ax,[2.6 6.5 6.5 2.6],[y(j) y(j) y(j+1) y(j+1)],cols{j},'EdgeColor',[.3 .4 .45]);
    text(ax,6.65,mean(y(j:j+1)),names{j},'FontSize',10);
end
text(ax,4.55,1.65,'BK7 prism','HorizontalAlignment','center','FontWeight','bold');
quiver(ax,1.05,.75,3.5,2.15,0,'Color',red,'LineWidth',2.5,'MaxHeadSize',.17);
quiver(ax,4.55,2.9,3.4,-2.15,0,'Color',red,'LineWidth',2.5,'MaxHeadSize',.17);
plot(ax,[4.55 4.55],[2.9 1.85],'k:'); text(ax,3.95,2.3,'\theta');
text(ax,.4,.45,'Plane-wave source'); text(ax,7.65,.45,'Detector'); text(ax,1.55,1.45,'Incident light','Rotation',31); text(ax,6.6,1.55,'Reflected light','Rotation',-31);
for j=1:5
    x=2.95+(j-1)*.75; plot(ax,[x-.13 x x+.13],[3.8 3.55 3.8],'Color',[.65 .12 .15],'LineWidth',1.8); plot(ax,x+.05,4.05+.12*mod(j,2),'o','MarkerFaceColor',[.45 .45 .5],'MarkerEdgeColor','none');
end
quiver(ax,3,5.15,0,-.6,0,'Color',[0 .5 .2]); quiver(ax,6,4.55,0,.6,0,'Color',[0 .5 .2]); text(ax,3,5.3,'Inlet','HorizontalAlignment','center'); text(ax,6,5.3,'Outlet','HorizontalAlignment','center');
text(ax,4.55,5.7,'Kretschmann SPR biosensor | 633 nm, TM','HorizontalAlignment','center','FontWeight','bold');
a=axes(f,'Position',[.77 .65 .19 .23]); plot(a,t,spr_reflectance(t,ri(1),opt,c),'b',t,spr_reflectance(t,ri(2),opt,c),'r'); xlim(a,[65 90]); ylim(a,[0 1]); title(a,'Simulated SPR'); xlabel(a,'Angle (deg)'); ylabel(a,'R'); savefigs(f,outDir,'Fig01_Schematic');
% Figure 2: configuration progression.
f=newfig(2,900,700); D=[0 40 0;10 40 0;10 40 1]; labels={'Ag','BaTiO_3/Ag','BaTiO_3/Ag/BP'}; V=zeros(3,9);
for j=1:3
    subplot(2,2,j); pairplot(t,ri,D(j,:),c,blue,red); title(sprintf('(%c) %s',96+j,labels{j})); V(j,:)=spr_pair(ri,D(j,:),c);
end
subplot(2,2,4); yyaxis left; bar((1:3)-.17,V(:,7),.32,'FaceColor',green); ylabel('Sensitivity (deg/RIU)'); ax=gca; ax.YColor=green; yyaxis right; bar((1:3)+.17,V(:,8),.32,'FaceColor',purple); ylabel('QF (RIU^{-1})'); ax.YColor=purple; set(ax,'XTick',1:3,'XTickLabel',labels); xtickangle(15); title('(d) Performance'); box on; savefigs(f,outDir,'Fig02_Configurations');
writearray(outDir,'Fig02_metrics',D,V);
% Figure 3: sequential thickness optimization.
f=newfig(3,1050,650); sweep={ (35:5:65).', (5:5:40).', (1:6).' }; fixed={[10 40 1],[10 50 1],[35 50 1]}; col=[2 1 3]; names={'Ag thickness (nm)','BaTiO_3 thickness (nm)','Number of BP layers'};
for j=1:3
    x=sweep{j}; W=zeros(numel(x),9); D=repmat(fixed{j},numel(x),1); D(:,col(j))=x;
    for k=1:numel(x), W(k,:)=spr_pair(ri,D(k,:),c); end
    subplot(2,2,j); yyaxis left; plot(x,W(:,7),'-o','Color',green,'MarkerFaceColor',green); ylabel('Sensitivity (deg/RIU)'); a=gca; a.YColor=green; hold on; targets=[50 35 5]; [~,k]=min(abs(x-targets(j))); plot(x(k),W(k,7),'p','MarkerSize',12,'MarkerFaceColor','y','MarkerEdgeColor',[.5 .4 0]);
    yyaxis right; if j==1, plot(x,W(:,4),'-s','Color',red,'MarkerFaceColor',red); ylabel('Minimum reflectance'); a.YColor=red; else, plot(x,W(:,8),'-s','Color',purple,'MarkerFaceColor',purple); ylabel('QF (RIU^{-1})'); a.YColor=purple; end
    xlabel(names{j}); title(sprintf('(%c)',96+j)); box on; writearray(outDir,sprintf('Fig03_sweep%d',j),D,W);
end
savefigs(f,outDir,'Fig03_Optimization');
% Figure 4: RI sweep and least-squares regression; residual standard error.
f=newfig(4,920,390); ns=linspace(1.335,1.405,8); A=zeros(size(ns)); C=jet(numel(ns)); subplot(1,2,1); hold on;
for j=1:numel(ns), plot(t,spr_reflectance(t,ns(j),opt,c),'Color',C(j,:)); m=spr_metrics(ns(j),opt,c); A(j)=m.angle; end
colormap(gca,C); caxis([ns(1) ns(end)]); cb=colorbar; ylabel(cb,'Analyte RI'); axis([60 90 0 1.02]); xlabel('Angle of incidence (deg)'); ylabel('Reflectance'); title('(a) RI response'); box on;
p=polyfit(ns,A,1); fit=polyval(p,ns); R2=1-sum((A-fit).^2)/sum((A-mean(A)).^2); sigma=sqrt(sum((A-fit).^2)/(numel(ns)-2));
subplot(1,2,2); errorbar(ns,A,sigma*ones(size(A)),'bo','MarkerFaceColor','b'); hold on; plot(ns,fit,'r-'); xlabel('Analyte RI'); ylabel('Resonance angle (deg)'); title('(b) Linear fit'); legend('Angle +/- residual SE','Linear fit','Location','northwest'); text(.97,.08,sprintf('R^2 = %.4f\nSE = %.2f deg',R2,sigma),'Units','normalized','HorizontalAlignment','right'); box on; savefigs(f,outDir,'Fig04_RI_Linearity'); writetable(table(ns(:),A(:),fit(:),'VariableNames',{'RI','Angle_deg','Fit_deg'}),fullfile(outDir,'Fig04_regression.csv'));
% Figure 5: field from complex TMM amplitudes, not a fitted exponential.
f=newfig(5,650,480); [z,E,H,PD,PDi,theta]=spr_field(c.fieldRI,opt,c); hold on; edges=[0 35 85 87.65 350]; shades={[.8 .96 .96],[.96 .88 .96],[.67 .75 .91],[1 1 .77]};
for j=1:4, patch([edges(j) edges(j+1) edges(j+1) edges(j)],[0 0 1.06 1.06],shades{j},'EdgeColor','none'); end
plot(z,E,'Color',[.22 .3 .8],'LineWidth',1.7); xline(edges(4)+PD,'k:'); plot([edges(4) edges(4)+PD],[1/exp(1) 1/exp(1)],'k-'); text(edges(4)+PD/2,0.32,sprintf('PD = %.1f nm',PD),'HorizontalAlignment','center'); text(17,.78,'BaTiO_3','Rotation',90,'HorizontalAlignment','center'); text(60,.78,'Ag','Rotation',90,'HorizontalAlignment','center'); text(92,.88,'BP'); text(200,.83,'Sensing medium','HorizontalAlignment','center'); xlabel('Distance from prism (nm)'); ylabel('Normalized |E| (a.u.)'); title(sprintf('RI = %.3f, angle = %.3f deg',c.fieldRI,theta)); axis([0 350 0 1.06]); box on; savefigs(f,outDir,'Fig05_Field'); writetable(table(z(:),E(:),H(:),'VariableNames',{'z_nm','E_normalized','H_normalized'}),fullfile(outDir,'Fig05_field.csv'));
% Figure 6: cancer cell RI pairs, Table 2 comparison.
cellNames={'Basal';'HeLa';'Jurkat';'PC-12';'MDA-MB-231';'MCF-7'}; pairs=[1.360 1.380;1.368 1.392;1.376 1.390;1.381 1.395;1.385 1.399;1.387 1.401]; pub=[208.50 2.01 2.07 103.73 .0733;258.75 2.67 2.33 96.91 .1945;272.14 2.49 1.53 109.29 .1626;321.43 3.03 1.49 106.08 .2613;383.57 3.84 1.40 99.89 .4245;417.86 4.26 1.37 98.09 .5784]; V=zeros(6,9); f=newfig(6,900,1000);
for j=1:6
    subplot(3,2,j); pairplot(t,pairs(j,:),opt,c,blue,red); xlim([65 90]); legend('Healthy','Cancerous','Location','southeast'); title(sprintf('(%c) %s',96+j,cellNames{j})); V(j,:)=spr_pair(pairs(j,:),opt,c); text(.04,.73,sprintf('S = %.2f deg/RIU\nQF = %.2f RIU^{-1}\nDA = %.2f\nRI: %.3f / %.3f',V(j,7),V(j,8),V(j,9),pairs(j,:)),'Units','normalized','FontSize',9);
end
savefigs(f,outDir,'Fig06_Cancer_Cells'); sim=V(:,[7 6 9 8 4]); T=table(cellNames,pairs(:,1),pairs(:,2),'VariableNames',{'Cell','Healthy_RI','Cancerous_RI'}); fields={'S','FWHM','DA','QF','Rmin'}; for j=1:5, T.([fields{j} '_sim'])=sim(:,j); T.([fields{j} '_paper'])=pub(:,j); T.([fields{j} '_error_pct'])=100*(sim(:,j)-pub(:,j))./pub(:,j); end; writetable(T,fullfile(outDir,'Table02_comparison.csv'));
fid=fopen(fullfile(outDir,'summary.txt'),'w'); fprintf(fid,'RI fit R2 %.8f; residual SE %.6f deg\nField RI %.3f, theta %.6f deg, amplitude PD %.6f nm, intensity PD %.6f nm\n',R2,sigma,c.fieldRI,theta,PD,PDi); fclose(fid);
% Solver equivalence and passivity checks.
R=spr_reflectance(t,ri(2),opt,c); Rm=spr_reflectance(t,ri(2),opt,c,'matrix'); assert(max(abs(R-Rm))<1e-10); assert(all(R>=0 & R<=1+1e-9)); disp(T); fprintf('All figures and data saved to %s\n',outDir);
end
function f=newfig(n,w,h), f=figure(n); clf(f); set(f,'Color','w','Position',[60 60 w h]); end
function pairplot(t,ri,d,c,b,r)
plot(t,spr_reflectance(t,ri(1),d,c),'Color',b); hold on; plot(t,spr_reflectance(t,ri(2),d,c),'Color',r); axis([60 90 0 1.03]); xlabel('Angle of incidence (deg)'); ylabel('Reflectance (a.u.)'); legend(sprintf('n_a = %.3f',ri(1)),sprintf('n_a = %.3f',ri(2)),'Location','southeast'); box on;
end
function savefigs(f,dir,name)
 drawnow; savefig(f,fullfile(dir,[name '.fig'])); exportgraphics(f,fullfile(dir,[name '.png']),'Resolution',300);
end
function writearray(dir,name,D,V)
T=array2table([D V],'VariableNames',{'BTO_nm','Ag_nm','BP_layers','Angle_low','Angle_high','Rmin_low','Rmin_high','FWHM_low','FWHM_high','Sensitivity','QF','DA'}); writetable(T,fullfile(dir,[name '.csv']));
end
