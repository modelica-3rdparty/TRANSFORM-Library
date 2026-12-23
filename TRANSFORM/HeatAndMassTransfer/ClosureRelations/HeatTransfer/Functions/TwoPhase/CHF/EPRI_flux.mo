within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.CHF;
function EPRI_flux "EPRI | Critical heat flux | Rod bundles"
  input SI.HeatFlux q_flux "Local heat flux";
  input SI.HeatFlux q_avg "Average heat flux from the inlet to this point, used with nu = true";
  input Real x_th "Local thermodynamic quality";
  input SItf.MassFlux G "Mass flux";
  input Real x_th_in "Thermodynamic quality at inlet";
  input SI.Pressure P_red "Reduced pressure (i.e., P/P_crit)";
  input SItf.NonDim K_g=1.0 "Grid spacer pressure loss coefficient, 1 for no correction";
  input Boolean cwall=false "= true to use the cold wall correction factor";
  input Boolean nu=false "= true to use the nonuniform heat flux correction factor";
  output SI.HeatFlux CHF "Critical heat flux prediction";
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
 Real B,H,D;
algorithm
  B:=C*F_g*F_C*F_nu;
  H:=(x_th - x_th_in);
  D:=max(0.0001, q_flux)*3.169983306e-7; //Allows for a solve when flux is zero during startup or times of no heat transfer.
  CHF :=((A*F_A - x_th_in)/(B + H/D))/3.169983306e-7; //(3.169983306e-4) "[BTU/ft^2-hr] to [W/m^2]";


  annotation (Documentation(info="<html>
<p>Critical heat flux of water in square rod bundles of pressurized and boiling water reactors, from the EPRI correlation [Reddy1983].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The local quality must not be below the inlet quality; below it, the correlation can give negative or very large values.</li>
<li>Flow and quality are those of one subchannel of the bundle. The correlation was made for these ranges [Cheng2003, p. 26-27]:</li>
</ul>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Range</th></tr>
<tr><td>Hydraulic diameter</td><td>8.9 to 14 mm</td></tr>
<tr><td>Pressure</td><td>0.4 to 17 MPa</td></tr>
<tr><td>Mass flux</td><td>300 to 5500 kg/(m2.s)</td></tr>
<tr><td>Thermodynamic quality</td><td>-0.25 to 0.75</td></tr>
</table>
<h4>References</h4>
<p>[Reddy1983] Reddy, D. G. and Fighetti, C. F. <i>Parametric Study of CHF Data, Volume 2: A Generalized Subchannel CHF Correlation for PWR and BWR Fuel Assemblies</i>. EPRI NP-2609, 1983.</p>
<p>[Cheng2003] Cheng, X. and M&uuml;ller, U. <i>Review on Critical Heat Flux in Water Cooled Reactors</i>. Forschungszentrum Karlsruhe, FZKA 6825, 2003.</p>
</html>"));
end EPRI_flux;
