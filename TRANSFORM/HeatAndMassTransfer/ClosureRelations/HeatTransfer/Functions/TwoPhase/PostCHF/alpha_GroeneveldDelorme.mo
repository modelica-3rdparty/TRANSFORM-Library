within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.TwoPhase.PostCHF;
function alpha_GroeneveldDelorme "Groeneveld and Delorme | Post-CHF | Vapor hotter than saturation, droplets in the core"
  extends TRANSFORM.Icons.Function;
  replaceable package Medium = Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium "Medium in the channel" annotation (choicesAllMatching=true);
  input SI.Length D_hyd "Hydraulic diameter";
  input SItf.MassFlux G "Mass flux; its sign has no effect";
  input SItf.NonDim x "Steam quality at thermodynamic equilibrium";
  input SI.AbsolutePressure p "Pressure";
  input SI.Temperature T_wall "Wall temperature";
  input SI.Temperature T_sat "Saturation temperature";
  input SI.Density rho_lsat "Density of saturated liquid";
  input SI.Density rho_vsat "Density of saturated vapor";
  input SI.DynamicViscosity mu_vsat "Dynamic viscosity of saturated vapor";
  input SI.ThermalConductivity lambda_vsat "Thermal conductivity of saturated vapor";
  input SI.SpecificHeatCapacity cp_vsat "Heat capacity of saturated vapor";
  input SI.SpecificEnthalpy h_lsat "Specific enthalpy of saturated liquid";
  input SI.SpecificEnthalpy h_vsat "Specific enthalpy of saturated vapor";
  input SI.Temperature T_max=1073 "Highest temperature at which properties of the medium are used";
  input Real inside=1 "Where it is 0 or below, the result has no effect in the calling model: a value for saturated vapor, without a property call";
  output SI.CoefficientOfHeatTransfer alpha "Coefficient of heat transfer, for the difference between wall and saturation temperature";
protected
  constant SI.HeatFlux q_unit=1 "Unit of the heat flux in the logarithms";
  SI.SpecificEnthalpy h_fg=h_vsat - h_lsat "Heat of evaporation";
  Real s=rho_vsat/rho_lsat "Density ratio";
  Real xe=min(1, max(0.05, x)) "Quality in the correlation";
  Real B=xe + s*(1 - xe) "Vapor velocity over that of the whole flow as vapor, without slip";
  SI.TemperatureDifference dT=max(2, min(T_wall, T_max) - T_sat) "Wall above saturation, at most up to T_max";
  SItf.MassFlux G_abs=max(1e-3, abs(G)) "Mass flux, not zero";
  Medium.ThermodynamicState state_wall "Vapor at the wall temperature";
  Medium.ThermodynamicState state "Vapor at the mean of wall and saturation temperature";
  SI.SpecificEnthalpy dh_wall "Enthalpy of vapor at the wall temperature above saturation";
  SI.SpecificHeatCapacity cp "Heat capacity of saturated vapor";
  SI.SpecificHeatCapacity cp_wall "Mean heat capacity from saturation to the wall temperature";
  SI.SpecificHeatCapacity cp_film "Mean heat capacity from saturation to half of it";
  Real b "Shape of the mean heat capacity between saturation and wall temperature";
  Real z_film "Enthalpy at half the wall temperature as a part of that at the full one";
  Real v_1 "First divided difference of the specific volume of vapor, relative to saturation, over the enthalpy as a part of that at the wall";
  Real v_2 "Second one";
  SI.CoefficientOfHeatTransfer alpha_v "Coefficient of the vapor for a velocity of the whole flow as vapor";
  Real c "Angle psi for a heat flux of 1 W/m2";
  Real f_void=exp(-(3*max(0.1, xe/B))^(-4)) "Effect of the void fraction";
  Real y "Logarithm of the heat flux in W/m2";
  Real y_a "Lower end of the range of y";
  Real y_b "Upper end of the range of y";
  Real r "Error at y";
  Real r_a "Error at y_a";
  Real r_b "Error at y_b";
  Integer side "End that was moved last";
  Integer k "Number of steps";
  function residual "Logarithm of the heat flux minus that of the correlation at this heat flux; rises with y"
    extends TRANSFORM.Icons.Function;
    input Real y "Logarithm of the heat flux in W/m2";
    input Real c "Angle psi for a heat flux of 1 W/m2";
    input SI.SpecificEnthalpy dh_max "Largest enthalpy of the vapor above saturation";
    input SI.SpecificEnthalpy h_fg "Heat of evaporation";
    input Real x "Quality at equilibrium";
    input Real s "Density ratio";
    input SI.CoefficientOfHeatTransfer alpha_v "Coefficient of the vapor for a velocity of the whole flow as vapor";
    input SI.TemperatureDifference dT "Wall above saturation";
    input SI.SpecificEnthalpy dh_wall "Enthalpy of vapor at the wall temperature above saturation";
    input SI.SpecificHeatCapacity cp "Heat capacity of saturated vapor";
    input SI.SpecificHeatCapacity cp_wall "Mean heat capacity from saturation to the wall temperature";
    input Real b "Shape of the mean heat capacity between saturation and wall temperature";
    input Real z_film "Enthalpy at half the wall temperature as a part of that at the full one";
    input Real v_1 "First divided difference of the relative specific volume of vapor";
    input Real v_2 "Second one";
    output Real r "Error";
  protected
    constant SI.HeatFlux q_unit=1 "Unit of the heat flux in the logarithm";
    SI.SpecificEnthalpy dh=dh_max*exp(-tan(min(1.57, c*exp(-0.09232*y)))) "Enthalpy of the vapor above saturation";
    Real x_a=min(1, x*h_fg/(h_fg + dh)) "Actual quality";
    Real z=min(1, dh/dh_wall) "Enthalpy as a part of that at the wall temperature";
    SI.TemperatureDifference dT_v=dh/(cp_wall + (cp - cp_wall)*(1 - z)/(1 + b*z))
      "Vapor above saturation: exact slope at saturation, exact value at half and at the full wall temperature";
    Real s_v=s/max(1, 1 + z*(v_1 + v_2*(z - z_film))) "Density ratio with the density of the vapor: exact at saturation, at half and at the full wall temperature";
  algorithm
    r := y - log(alpha_v*(x_a + s_v*(1 - x_a))^0.8774*max(1e-6*dT, dT - dT_v)/q_unit);
  end residual;
algorithm
  if inside <= 0 then
    alpha := 0.008348*lambda_vsat/D_hyd*(abs(G)*D_hyd/mu_vsat*B)^0.8774*(mu_vsat*cp_vsat/lambda_vsat)^0.6112;
    return;
  end if;
  state_wall := Medium.setState_pTX(p, TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(p, T_sat + dT, Medium.mediumName == "R134a_ph"), Medium.X_default);
  state := Medium.setState_pTX(p, TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(p, T_sat + 0.5*dT, Medium.mediumName == "R134a_ph"), Medium.X_default);
  dh_wall := Medium.specificEnthalpy(state_wall) - h_vsat;
  cp_wall := dh_wall/dT;
  cp_film := (Medium.specificEnthalpy(state) - h_vsat)/(0.5*dT);
  // Some media give no heat capacity at saturation (0): then extrapolated from the two mean values
  cp := if cp_vsat > 1 then cp_vsat else 2*cp_film - cp_wall;
  z_film := 0.5*cp_film/cp_wall;
  b := max(0, (cp - cp_wall)*(1 - z_film)/max(1e-3*cp_wall, cp_film - cp_wall) - 1)/z_film;
  v_1 := (rho_vsat/Medium.density(state) - 1)/z_film;
  v_2 := (rho_vsat*(1/Medium.density(state_wall) - 1/Medium.density(state))/(1 - z_film) - v_1);
  alpha_v := 0.008348*Medium.thermalConductivity(state)/D_hyd*(G_abs*D_hyd/Medium.dynamicViscosity(state))^0.8774*Medium.prandtlNumber(state)^0.6112;
  c := 0.13864*(mu_vsat*cp/lambda_vsat)^0.2031*(G_abs*D_hyd/mu_vsat*B)^0.20006*(1.3072 - 1.0833*xe + 0.8455*xe^2)*(q_unit*D_hyd*cp/(lambda_vsat*h_fg))^(-0.09232);
  // The heat flux is on both sides of the correlation. The error rises with it, so there is one solution, and it is
  // found between two ends (regula falsi, Illinois form), close enough for a result that is smooth for the solver.
  y_b := log(alpha_v*dT/q_unit);
  y_a := y_b - 20;
  r_b := residual(y_b, c, h_fg*f_void, h_fg, max(0.05, x), s, alpha_v, dT, dh_wall, cp, cp_wall, b, z_film, v_1, v_2);
  r_a := residual(y_a, c, h_fg*f_void, h_fg, max(0.05, x), s, alpha_v, dT, dh_wall, cp, cp_wall, b, z_film, v_1, v_2);
  y := y_b;
  r := r_b;
  side := 0;
  k := 0;
  while abs(r) > 1e-11 and y_b - y_a > 1e-12 and k < 80 loop
    y := (y_a*r_b - y_b*r_a)/(r_b - r_a);
    r := residual(y, c, h_fg*f_void, h_fg, max(0.05, x), s, alpha_v, dT, dh_wall, cp, cp_wall, b, z_film, v_1, v_2);
    if r > 0 then
      y_b := y;
      r_b := r;
      r_a := if side == 1 then 0.5*r_a else r_a;
      side := 1;
    else
      y_a := y;
      r_a := r;
      r_b := if side == -1 then 0.5*r_b else r_b;
      side := -1;
    end if;
    k := k + 1;
  end while;
  alpha := q_unit*exp(y)/dT;
  annotation (Inline=false, LateInline=false, Documentation(info="<html>
<p>Heat transfer coefficient past the critical heat flux, where droplets flow in the core of the channel and only vapor touches the wall [Groeneveld1976; NRC2011, Eq. D.88, D.89 and D.93 to D.98]. The vapor is hotter than saturation, by an amount that rises with the heat flux and falls with the mass flux.</p>
<h4>Equations</h4>
<pre>q = 0.008348*lambda_vf/D_hyd*(G*D_hyd/mu_vf*(x_a + rho_v/rho_lsat*(1 - x_a)))^0.8774*Pr_vf^0.6112*(T_wall - T_v)
x_a = x*h_fg/(h_v - h_lsat)
h_v = h_vsat + h_fg*exp(-tan(psi))*exp(-1/(3*a)^4)
psi = 0.13864*Pr_vsat^0.2031*(G*D_hyd/mu_vsat*x/a)^0.20006*(q*D_hyd*cp_vsat/(lambda_vsat*h_fg))^(-0.09232)*(1.3072 - 1.0833*x + 0.8455*x^2)
a = x/(x + rho_vsat/rho_lsat*(1 - x))
alpha = q/(T_wall - T_sat)</pre>
<p><code>q</code> is the heat flux, <code>x</code> the quality at equilibrium, <code>x_a</code> the actual one, and <code>T_v</code> and <code>rho_v</code> are the temperature and the density of vapor at the enthalpy <code>h_v</code>. The index <code>vf</code> means vapor at the mean of wall and saturation temperature. The heat flux stands on both sides; for a given wall temperature there is one solution, which the function finds.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For water in vertical tubes, annuli and rod bundles. The film has to be dry over some length: close behind the dryout front the real coefficient is higher.</li>
<li>Drops that touch the wall and radiation are neglected.</li>
<li>Below about 5 bar and for other fluids the result is an extrapolation.</li>
<li><code>T_v</code> and <code>rho_v</code> are calculated from <code>h_v</code> with the values at saturation, at the wall temperature and halfway to it, not with a call of the medium for each step. The wall counts as at least 2 K hotter than saturation and as at most <code>T_max</code>, and the quality as at least 0.05.</li>
</ul>
<h4>References</h4>
<p>[Groeneveld1976] D.C. Groeneveld, G.G.J. Delorme, <i>Prediction of thermal non-equilibrium in the post-dryout regime</i>, Nuclear Engineering and Design 36, 17-26, 1976.</p>
<p>[NRC2011] <i>FRAPTRAN 1.4: A Computer Code for the Transient Analysis of Oxide Fuel Rods</i>. NUREG/CR-7023, Vol. 1, Appendix D, U.S. Nuclear Regulatory Commission, 2011.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Functions/TwoPhase/PostCHF/alpha_GroeneveldDelorme.html\">Heat transfer after dryout</a> (web page).</p>
</html>"));
end alpha_GroeneveldDelorme;
