function refresh_time_figures()
root='C:/git/ThesisWorks_DisturbanceObserverDcMotor'; load(fullfile(root,'report','work','time_traces.mat')); dest=fullfile(root,'report','figures');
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
a=readtable(fullfile(dest,'simulation_tracking.csv'));
ts=logs.getElement('Komut_Poz').Values;
[tu,idx]=unique(ts.Time,'last');
a.Komut_Poz=interp1(tu,reshape(ts.Data(idx),[],1),a.Time_s,'previous','extrap');
writetable(a,fullfile(dest,'simulation_tracking.csv'));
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





