function run_fdtd_check(angles,opt,outDir)
% Optional independent time-domain check. EXPENSIVE: start with one angle.
% Example: run_fdtd_check(75,struct('dz',.53,'time_fs',300))
% For paper-like sweep: run_fdtd_check(60:.1:89.5,struct('dz',.2,'time_fs',1000))
% The sweep is not needed for main-paper figures and is not run automatically.
if nargin<1, angles=75; end
if nargin<2, opt=struct('dz',.53,'time_fs',300); end
if nargin<3, outDir=fullfile(fileparts(fileparts(mfilename('fullpath'))),'FDTD_output'); end
if ~exist(outDir,'dir'), mkdir(outDir); end
c=spr_config(); angles=angles(:); A=[];
for na=c.testRI
    R=zeros(size(angles)); for j=1:numel(angles), [R(j),info]=spr_fdtd_tm(angles(j),na,c.opt,c,opt); fprintf('RI %.3f, angle %.3f, R %.6f (%d steps)\n',na,angles(j),R(j),info.steps); end
    T=spr_reflectance(angles,na,c.opt,c); A=[A; [na*ones(size(angles)) angles T R]]; %#ok<AGROW>
end
writetable(array2table(A,'VariableNames',{'RI','Angle_deg','TMM_R','FDTD_R'}),fullfile(outDir,'fdtd_comparison.csv'));
figure('Color','w'); hold on;
for na=c.testRI, i=A(:,1)==na; plot(A(i,2),A(i,3),'-o','DisplayName',sprintf('TMM %.3f',na)); plot(A(i,2),A(i,4),'--s','DisplayName',sprintf('FDTD %.3f',na)); end
xlabel('Angle (degree)'); ylabel('Reflectance'); legend('Location','best'); box on;
exportgraphics(gcf,fullfile(outDir,'FDTD_comparison.png'),'Resolution',300);
end
