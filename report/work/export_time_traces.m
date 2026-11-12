function export_time_traces()
root='C:/git/ThesisWorks_DisturbanceObserverDcMotor';
cd(root);set(groot,'defaultFigureVisible','off');Main;
load_system(fullfile(root,'Model.slx'));
tags={'Komut_Poz','Disli_Poz','Komut_Hiz','Disli_Hiz','Komut_Tork','Motor_Tork','Disli_Tork','Tork_Engel'};
for k=1:numel(tags)
 b=find_system('Model','SearchDepth',1,'BlockType','Goto','GotoTag',tags{k});
 assert(~isempty(b),['Signal missing: ' tags{k}]);
 p=get_param(b{1},'PortHandles');line=get_param(p.Inport(1),'Line');
 assert(line~=-1,['Unconnected: ' tags{k}]);
 srcport=get_param(line,'SrcPortHandle');
 set_param(srcport,'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',tags{k});
end
set_param('Model','SignalLogging','on','SignalLoggingName','logsout','SimMechanicsOpenEditorOnUpdate','off');
disp('STARTING TRACE SIMULATION');
in=Simulink.SimulationInput('Model');
vars={'M1','G1','L1','Joint1','Wall','kontrolculer','g'};
for vi=1:numel(vars), in=in.setVariable(vars{vi},eval(vars{vi})); end
in=in.setModelParameter('StopTime','12','ReturnWorkspaceOutputs','on');
out=sim(in);
logs=out.logsout;
dest=fullfile(root,'report','figures');
save(fullfile(root,'report','work','time_traces.mat'),'logs','Wall','G1','M1');
f=figure('Visible','off','Position',[0 0 1100 1000]);
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');
nexttile;hold on;
drawsig(logs,'Komut_Poz',1,'Reference');drawsig(logs,'Disli_Poz',1,'Load angle');
yline(Wall.theta,':','HandleVisibility','off');
ylabel('Angle (rad)');title('Position tracking and wall contact');styleaxis();
nexttile;hold on;
drawsig(logs,'Komut_Hiz',1,'Reference');drawsig(logs,'Disli_Hiz',1,'Load speed');
ylabel('Speed (rad/s)');title('Load-side speed');styleaxis();
nexttile;hold on;
drawsig(logs,'Komut_Tork',1000,'Command');drawsig(logs,'Motor_Tork',1000,'Motor torque');
ylabel('Torque (mNm)');title('Motor-shaft torque: command and actual');styleaxis();
nexttile;hold on;
drawsig(logs,'Disli_Tork',1,'Gear output');drawsig(logs,'Tork_Engel',1,'Wall resistance');
yline(G1.tauMax,':','HandleVisibility','off');
ylabel('Torque (Nm)');xlabel('Time (s)');title('Load-side torque balance');styleaxis();
exportgraphics(f,fullfile(dest,'simulation_tracking.png'),'Resolution',180);close(f);
% Export decimated common-grid numerical traces for a compact reusable dataset.
t=(0:.002:12)';
a=table(t,'VariableNames',{'Time_s'});
for k=1:numel(tags)
 ts=logs.getElement(tags{k}).Values;
 [tu,idx]=unique(ts.Time,'last');vals=ts.Data;
 method='linear'; if strcmp(tags{k},'Komut_Poz'), method='previous'; end
 a.(tags{k})=interp1(tu,reshape(vals(idx),[],1),t,method,'extrap');
end
writetable(a,fullfile(dest,'simulation_tracking.csv'));
disp('FINAL [angle speed gearTorque wallTorque]'); disp([a.Disli_Poz(end),a.Disli_Hiz(end),a.Disli_Tork(end),a.Tork_Engel(end)]);
mods={'Engel','Disli Kutusu','HizPozKontrolcu'};
names={'module_contact','module_gear','module_control'};
for k=1:numel(mods)
 try
 print(['-sModel/' mods{k}],'-dpng','-r150',fullfile(dest,[names{k} '.png']));
 catch err,disp(err.message);
 end
end
close_system('Model',0);
disp('TRACE EXPORT COMPLETE');
end
function drawsig(logs,name,scale,label)
ts=logs.getElement(name).Values;
if strcmp(name,'Komut_Poz'), stairs(ts.Time,scale*squeeze(ts.Data),'LineWidth',1.1,'DisplayName',label);
else, plot(ts.Time,scale*squeeze(ts.Data),'LineWidth',1.1,'DisplayName',label); end
end
function styleaxis()
grid on;xlim([0 12]);set(gca,'FontSize',10);
lg=legend('Location','northeast');lg.FontSize=8;lg.Box='off';
end





