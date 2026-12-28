within TRANSFORM.Media;
model BaseProperties2Phase "Properties of a fluid that boils or condenses, from its state"
  replaceable package Medium = Modelica.Media.Water.StandardWater
   constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium
                                                    "Medium in component"
   annotation(choicesAllMatching=true);
  replaceable model VoidFraction =
      TRANSFORM.Fluid.ClosureRelations.VoidFraction.Homogeneous_wSlipVelocity
    constrainedby TRANSFORM.Fluid.ClosureRelations.VoidFraction.PartialVoidFraction
    "Void fraction from the quality and the densities of the saturated states"
    annotation (choicesAllMatching=true);
  VoidFraction voidFraction(
    x_abs=x_abs,
    rho_p=rho_lsat,
    rho_s=rho_vsat)             annotation(Placement(transformation(extent={{-8,-8},
            {8,8}})));
//   replaceable function alphaVoid =
//   TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions.alphaV_Homogeneous_wSlipRatio
//     "Void fraction model" annotation(choicesAllMatching=true);
  input Medium.ThermodynamicState state "Medium state" annotation(Dialog(group="Inputs"));
//   input Units.NonDim S = 1.0 "Slip ratio for void fraction" annotation(Dialog(group="Inputs"));
  constant SI.Pressure p_crit = Medium.fluidConstants[1].criticalPressure "Critical pressure";
  constant SI.Temperature T_crit = Medium.fluidConstants[1].criticalTemperature "Critical temperature";
  SI.SpecificEnthalpy h "Fluid specific enthalpy";
  SI.Density d "Fluid density";
  SI.Temperature T "Fluid temperature";
  SI.Pressure p "Fluid pressure";
  SItf.NonDim x_th "Thermodynamic quality";
  SItf.NonDim x_abs "Absolute mass quality (0<x<1)";
  SItf.VoidFraction alphaV "Void fraction";
  Medium.DynamicViscosity mu "Dynamic viscosity";
  Medium.ThermalConductivity lambda "Thermal conductivity";
  Medium.SaturationProperties sat "Properties of saturated fluid";
  Medium.ThermodynamicState bubble "Bubble point state";
  Medium.ThermodynamicState dew "Dew point state";
  Medium.SpecificEnthalpy h_lsat "Saturated liquid specific enthalpy";
  Medium.SpecificEnthalpy h_vsat "Saturated vapour specific enthalpy";
  Medium.SpecificEnthalpy h_lv "Latent heat of vaporization";
  SI.Density rho_lsat "Saturated liquid density";
  Medium.DynamicViscosity mu_lsat "Dynamic viscosity at bubble point";
  Medium.ThermalConductivity lambda_lsat "Thermal conductivity at bubble point";
  Medium.SpecificHeatCapacity cp_lsat
    "Specific heat capacity at bubble point";
  Medium.SurfaceTension sigma "Surface tension";
  SI.Density rho_vsat "Saturated vapour density";
  Medium.DynamicViscosity mu_vsat "Dynamic viscosity at dew point";
  Medium.ThermalConductivity lambda_vsat "Thermal conductivity at dew point";
  Medium.SpecificHeatCapacity cp_vsat "Specific heat capacity at dew point";
equation
     h = Medium.specificEnthalpy(state);
     d = noEvent(
          if h <= h_lsat then
            Medium.density(state)
          else if h >= h_vsat then
            Medium.density(state)
          else
            alphaV*rho_vsat + (1-alphaV)*rho_lsat);
     T = Medium.temperature(state);
     p = Medium.pressure(state);
     mu=Medium.dynamicViscosity(state);
     lambda=Medium.thermalConductivity(state);
     sat = Medium.setSat_p(p);
     bubble = Medium.setBubbleState(sat, 1);
     dew = Medium.setDewState(sat, 1);
     h_lsat = bubble.h;
     h_vsat = dew.h;
     h_lv = h_vsat - h_lsat;
     rho_lsat = bubble.d;
     mu_lsat = Medium.dynamicViscosity(bubble);
     lambda_lsat = Medium.thermalConductivity(bubble);
     // Some media (R134a) give 0 on the saturation line: then the value just outside the two-phase region
     cp_lsat = noEvent(if Medium.heatCapacity_cp(bubble) > 1 then Medium.heatCapacity_cp(bubble) else Medium.heatCapacity_cp(Medium.setState_phX(p, h_lsat - 1e-4*h_lv, Medium.X_default)));
     sigma = Medium.surfaceTension(sat);
     rho_vsat = dew.d;
     mu_vsat = Medium.dynamicViscosity(dew);
     lambda_vsat = Medium.thermalConductivity(dew);
     cp_vsat = noEvent(if Medium.heatCapacity_cp(dew) > 1 then Medium.heatCapacity_cp(dew) else Medium.heatCapacity_cp(Medium.setState_phX(p, h_vsat + 1e-4*h_lv, Medium.X_default)));
     x_th = (h- h_lsat)/(h_vsat-h_lsat);
//      x_abs = noEvent(if h <= h_lsat then 0 else if h >= h_vsat then 1 else (h
//           - h_lsat)/(h_vsat - h_lsat));
     x_abs = noEvent(if p/p_crit < 1.0 then max(0.0, min(1.0, (h - h_lsat)/max(h_vsat - h_lsat,
    1e-6))) else 1.0);
     alphaV = voidFraction.alphaV;
//       alphaVoid(
//       x_abs,
//       rho_lsat,
//       rho_vsat,
//       S);
  annotation (defaultComponentName="mediaProps",
    Documentation(info="<html>
<p>Properties of a fluid that boils or condenses, from its state: those of the fluid itself, as in <a href=\"modelica://TRANSFORM.Media.BaseProperties1Phase\">BaseProperties1Phase</a>, those of the saturated liquid and the saturated vapor at the same pressure, the quality and the void fraction.</p>
<h4>Equations</h4>
<pre>x_th = (h - h_lsat)/(h_vsat - h_lsat)
d = alphaV*rho_vsat + (1 - alphaV)*rho_lsat   between the saturated states</pre>
<h4>Assumptions and limits</h4>
<ul>
<li><code>x_th</code> is below 0 in subcooled liquid and above 1 in superheated vapor; <code>x_abs</code> is the same limited to 0 ... 1.</li>
<li><code>alphaV</code> comes from <code>VoidFraction</code>. When the vapor moves faster than the liquid, <code>d</code> is therefore larger than the density that the medium gives for the state.</li>
<li><code>mu</code> and <code>lambda</code> of a mixture are what the medium returns for that state, which is not a property of a real mixture; use the values of the saturated states.</li>
<li>The saturated states exist only below the critical pressure. Above it <code>x_abs</code> is 1.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/BaseProperties2Phase.html\">Building blocks for media, and lithium</a> (web page).</p>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Ellipse(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid), Text(
          extent={{-48,20},{46,-12}},
          textColor={0,0,0},
          textString="%name")}),                       Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end BaseProperties2Phase;
