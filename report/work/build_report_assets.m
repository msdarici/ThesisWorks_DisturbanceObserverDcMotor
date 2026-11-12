function build_report_assets()
root='C:/git/ThesisWorks_DisturbanceObserverDcMotor';
cd(root); set(groot,'defaultFigureVisible','off');
Main;
out=fullfile(root,'report','figures');
load_system(fullfile(root,'Model.slx'));
mods={'Motor','Disli','HizPozKontrolcu','Motor Surtunme Modeli'};
files={'module_motor','module_gear','module_control','module_friction'};
for k=1:numel(mods)
 try
  print(['-sModel/' mods{k}],'-dpng','-r150',fullfile(out,[files{k} '.png']));
 catch err
  disp(['Module image unavailable: ' mods{k} ': ' err.message]);
 end
end
s=tf('s'); wi=5000*2*pi; wv=500*2*pi; kx=kontrolculer.poz.Kp;
Pi=1/(M1.Ls*s+M1.Rs); Ci=kontrolculer.akim.Kp+kontrolculer.akim.Ki/s;
Li=minreal(Ci*Pi); Ti=minreal(feedback(Li,1));
Pv=G1.N/(Joint1.J*s+Joint1.B);
Cv=kontrolculer.hiz.Kp+kontrolculer.hiz.Ki/s;
Lv0=minreal(Cv*Pv); Lv=minreal(Cv*Ti*Pv); Tv=minreal(feedback(Lv,1));
Lp=minreal(kx*Tv/s); Tp=minreal(feedback(Lp,1));
w=logspace(-1,6,1500);
f=figure('Visible','off','Position',[0 0 1100 780]);
tiledlayout(3,2,'TileSpacing','compact','Padding','compact');
Ls={Li,Lv,Lp}; Ts={Ti,Tv,Tp}; titles={'Current','Load speed','Position'};
for k=1:3
 nexttile;
 if k==2
  semilogx(w,20*log10(squeeze(abs(freqresp(Lv0,w)))),'--', ...
           w,20*log10(squeeze(abs(freqresp(Lv,w)))),'-','LineWidth',1.15);
  lg=legend('Ideal current','Finite current','Location','northeast');lg.FontSize=7;lg.Box='off';
 else
  semilogx(w,20*log10(squeeze(abs(freqresp(Ls{k},w)))),'LineWidth',1.15);
 end
 yline(0,':','HandleVisibility','off');grid on;title([titles{k} ': open loop']);
 ylabel('Magnitude (dB)');xlabel('omega (rad/s)');ylim([-80 80]);set(gca,'FontSize',9);
 nexttile;
 semilogx(w,20*log10(squeeze(abs(freqresp(Ts{k},w)))),'LineWidth',1.15);
 yline(-3,':','HandleVisibility','off');grid on;title([titles{k} ': closed loop']);
 ylabel('Magnitude (dB)');xlabel('omega (rad/s)');ylim([-70 5]);set(gca,'FontSize',9);
end
exportgraphics(f,fullfile(out,'cascade_bode.png'),'Resolution',180);close(f);
delta=linspace(-.1,.6,600);
f=figure('Visible','off','Position',[0 0 1000 390]);
tiledlayout(1,2,'TileSpacing','compact');
nexttile;hold on;
for v=[-1 0 1]
 res=(delta>0).*max(0,Wall.Ke*delta+Wall.De*v);
 plot(delta,res,'LineWidth',1.3,'DisplayName',sprintf('w = %+g rad/s',v));
end
xline(0,':','HandleVisibility','off');grid on;xlabel('Penetration (rad)');ylabel('Resistance (Nm)');
lg=legend('Location','northwest');lg.FontSize=8;title('Unilateral contact law');
nexttile;hold on;angles=linspace(Wall.theta,2.15,400);
plot(angles,Wall.Ke*(angles-Wall.theta),'LineWidth',1.4);
plot(angles,G1.tauMax+Joint1.tau_yuk_katsayisi*sin(angles),'--','LineWidth',1.4);
plot(2.036,1.824,'o','MarkerSize',6);
grid on;xlabel('Load angle (rad)');ylabel('Torque (Nm)');
lg=legend('Spring','Drive + gravity','Reported point','Location','northwest');lg.FontSize=8;
title('Static balance');
exportgraphics(f,fullfile(out,'contact_curves.png'),'Resolution',180);close(f);
disp([Joint1.J Joint1.B Wall.De kontrolculer.hiz.Kp kontrolculer.hiz.Ki kx]);
close_system('Model',0); disp('REPORT ASSETS COMPLETE');
end

