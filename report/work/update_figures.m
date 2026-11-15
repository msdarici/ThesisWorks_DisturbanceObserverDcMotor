function update_figures(replotOnly)
root=fileparts(fileparts(fileparts(mfilename('fullpath'))));
cd(root);
set(groot,'defaultFigureVisible','off');
Main;
dest=fullfile(root,'report','figures');
if nargin>0 && replotOnly
    drawTracking(readtable(fullfile(dest,'bilateral_tracking.csv')),Wall,G1,dest);
    return
end
s=tf('s');
wi=2*pi*5000; wv=2*pi*500; kx=kontrolculer.poz.Kp;
Li=wi/s; Ti=feedback(Li,1);
Lv=wv*Ti/s; Tv=feedback(Lv,1);
Lx=kx*Tv/s; Tx=feedback(Lx,1);
L={Li,Lv,Lx}; T={Ti,Tv,Tx}; names={'Current';'Load speed';'Position'};
markers=zeros(3,3);
f=figure('Position',[0 0 1160 850],'Color','w');
tiledlayout(3,2,'TileSpacing','compact','Padding','compact');
for k=1:3
    [~,pm,~,wc]=margin(L{k});
    wb=bandwidth(T{k});
    markers(k,:)=[wc wb pm];
    drawBode(nexttile,L{k},wc,0,[names{k} ' | open loop']);
    drawBode(nexttile,T{k},wb,20*log10(dcgain(T{k}))-3,[names{k} ' | closed loop']);
end
exportgraphics(f,fullfile(dest,'cascade_bode.png'),'Resolution',200);
target=[wi;wv;kx]; wc=markers(:,1); wb=markers(:,2);
summary=table(names,target/(2*pi),target,wc/(2*pi),wc,wb/(2*pi),wb,markers(:,3),...
    'VariableNames',{'Loop','Target_Hz','Target_rad_s','Crossover_Hz','Crossover_rad_s','Bandwidth_Hz','Bandwidth_rad_s','PhaseMargin_deg'});
writetable(summary,fullfile(dest,'bandwidth_summary.csv'));
disp(summary);
close all;
load_system(fullfile(root,'Model.slx'));
top={'Master_Pozisyon','Slave_Pozisyon','Operator_Tork','Master_Tork','Master_komut_Tork','Master_Hiz','Slave_Tork'};
for k=1:numel(top)
    mark('Model',top{k},top{k});
end
mark('Model/SLAVE SIDE','Tork_Engel','WallTorque');
mark('Model/SLAVE SIDE','Komut_Tork','SlaveTorqueCommand');
in=Simulink.SimulationInput('Model');
vars={'M1','G1','L1','Joint1','Wall','kontrolculer','g','RFOB1'};
for k=1:numel(vars)
    in=in.setVariable(vars{k},eval(vars{k}));
end
in=in.setModelParameter('StopTime','6','SignalLogging','on','SignalLoggingName','logsout',...
    'ReturnWorkspaceOutputs','on','SimMechanicsOpenEditorOnUpdate','off');
out=sim(in);
t=(0:.001:6)';
A=table(t,'VariableNames',{'Time_s'});
tags=[top {'WallTorque','SlaveTorqueCommand'}];
for k=1:numel(tags)
    sig=out.logsout.getElement(tags{k}).Values;
    [tu,idx]=unique(sig.Time,'last');
    method='linear';
    if strcmp(tags{k},'Operator_Tork')
        method='previous';
    end
    A.(tags{k})=interp1(tu,squeeze(sig.Data(idx)),t,method,'extrap');
end
writetable(A,fullfile(dest,'bilateral_tracking.csv'));
drawTracking(A,Wall,G1,dest);
disp(A(end,:));
close_system('Model',0);
end

function drawTracking(A,Wall,G1,dest)
t=A.Time_s;
f=figure('Position',[0 0 940 830],'Color','w');
tiledlayout(4,1,'TileSpacing','compact','Padding','compact');
nexttile;plot(t,[A.Master_Pozisyon A.Slave_Pozisyon],'LineWidth',1.4);hold on;
yline(Wall.theta,':'); ylabel('Angle (rad)');legend('Master','Slave','Wall','Location','southeast');grid on
nexttile;plot(t,A.Master_Pozisyon-A.Slave_Pozisyon,'LineWidth',1.4);ylabel('Angle error (rad)');grid on
nexttile;plot(t,[A.WallTorque A.Slave_Tork],'LineWidth',1.4);ylabel('Slave torque (N m)');legend('Wall','RFOB','Location','southeast');grid on
nexttile;stairs(t,A.Operator_Tork,'LineWidth',1.4);hold on;
plot(t,[G1.N*A.Master_komut_Tork A.Master_Tork],'LineWidth',1.4);
ylabel('Master torque (N m)');xlabel('Time (s)');legend('Operator','Reflected command','Motor x N','Location','best');grid on
exportgraphics(f,fullfile(dest,'bilateral_tracking.png'),'Resolution',190);
close(f);
end

function drawBode(ax,sys,wMark,level,titleText)
hz=wMark/(2*pi);
freq=hz*logspace(-2,2,900);
semilogx(ax,freq,20*log10(squeeze(abs(freqresp(sys,2*pi*freq)))),'LineWidth',1.4);
hold(ax,'on');
yline(ax,level,':',sprintf('%g dB',level),'LabelHorizontalAlignment','left');
xline(ax,hz,':');
semilogx(ax,hz,level,'o','MarkerFaceColor',[.75 .28 .1],'MarkerEdgeColor','none');
text(ax,hz*1.15,level+7,sprintf('%.4g Hz\n%.4g rad/s',hz,wMark),'FontSize',9);
grid(ax,'on');title(ax,titleText);ylabel(ax,'Magnitude (dB)');xlabel(ax,'Frequency (Hz)');
ylim(ax,[-65 55]);
end

function mark(system,tag,label)
block=find_system(system,'SearchDepth',1,'BlockType','Goto','GotoTag',tag);
assert(isscalar(block),'Expected one Goto for %s in %s',tag,system);
ports=get_param(block{1},'PortHandles');
src=get_param(get_param(ports.Inport(1),'Line'),'SrcPortHandle');
set_param(src,'DataLogging','on','DataLoggingNameMode','Custom','DataLoggingName',label);
end




