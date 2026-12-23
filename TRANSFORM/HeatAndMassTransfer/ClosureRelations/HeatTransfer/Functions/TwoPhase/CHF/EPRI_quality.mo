within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF;
function EPRI_quality "EPRI | Critical quality | Rod bundles"
  input SI.HeatFlux q_flux "Local heat flux";
  input SI.HeatFlux q_avg "Average heat flux from the inlet to this point, used with nu = true";
  input Real x_th "Local thermodynamic quality";
  input SItf.MassFlux G "Mass flux";
  input SI.Pressure P_red "Reduced pressure (i.e., P/P_crit)";
  input SItf.NonDim K_g=1.0 "Grid spacer pressure loss coefficient, 1 for no correction";
  input Boolean cwall=false "= true to use the cold wall correction factor";
  input Boolean nu=false "= true to use the nonuniform heat flux correction factor";
  output SItf.NonDim x_CHF "Critical quality prediction";
protected
  Real P[8]={0.5328,0.1212,1.6151,1.4066,-0.3040,0.4843,-0.3285,-2.0749} "EPRI Regressed Constants";
  // Convert from SI to English Units
  Real G_en=abs(G)*7.3733812*10^(-4) "[kg/m^2-s] to [Mlbm/ft^2-hr]";
  // EPRI Defined Variables, for heat flux in MBtu/(ft^2.hr): 1 W/m^2 = 3.169983306e-7 MBtu/(ft^2.hr)
  Real A=P[1]*P_red^(P[2])*G_en^(P[5] + P[7]*P_red);
  Real C=P[3]*P_red^(P[4])*G_en^(P[6] + P[8]*P_red);
  // Grid spacer effect correction factor
  Real F_g=1.3 - 0.3*K_g;
  // Cold wall effect correction factors
  Real F_A=if cwall then G_en^(0.1) else 1.0;
  Real F_C=if cwall then 1.183*G_en^(0.1) else 1.0;
  // Nonuniform effect correction factor
  Real Y = q_avg/max(0.0001,q_flux);
  Real F_nu = if nu then 1 + (1-Y)/(1+G_en) else 1.0;
algorithm
  x_CHF :=A*F_A - q_flux*3.169983306e-7*C*F_g*F_C*F_nu;
  annotation (Documentation(info="<html>
<p>Quality at which the heat flux becomes critical, from the same correlation as <code>EPRI_flux</code>, solved for the quality. Range and references are on the page of that function.</p>
</html>"));
end EPRI_quality;
