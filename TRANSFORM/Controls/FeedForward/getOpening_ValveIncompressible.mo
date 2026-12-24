within TRANSFORM.Controls.FeedForward;
model getOpening_ValveIncompressible
  "Valve opening for a wanted mass flow rate"
 extends Modelica.Blocks.Interfaces.SO;
 extends TRANSFORM.Fluid.Valves.BaseClasses.PartialValveBase;
  input Modelica.Units.SI.Pressure dp "Pressure drop over the valve"
    annotation (Dialog(group="Inputs"));
  input Modelica.Units.SI.MassFlowRate m_flow_ref "Wanted mass flow rate"
    annotation (Dialog(group="Inputs"));
  input Modelica.Units.SI.Density d=d_nom "Density at the valve inlet"
    annotation (Dialog(group="Inputs"));
  Real z "Pressure drop as a fraction of dp_nom";
  Real sqrtz "Square root of z, smooth through zero";
equation
  z = dp/dp_nom;
  sqrtz = noEvent(z/sqrt(abs(z) + b));
  m_flow_ref = valveCharacteristic(y)*Av_internal*sqrt(d*dp_nom)*sqrtz;
  //m_flow_ref = valveCharacteristic(y)*Av_internal*sqrt(d)*Modelica.Fluid.Utilities.regRoot(dp_nom)
  annotation (defaultComponentName="getOpening",
          Icon(coordinateSystem(preserveAspectRatio=false), graphics={
                                          Text(
          extent={{-60,58},{54,-58}},
          textColor={0,0,0},
          textString="output
=
f(inputs)")}),
Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Opening at which a <a href=\"modelica://TRANSFORM.Fluid.Valves.ValveIncompressible\">ValveIncompressible</a> passes the flow <code>m_flow_ref</code> at the pressure drop <code>dp</code>, for use as a feed forward signal. It solves</p>
<pre>m_flow_ref = valveCharacteristic(y)*Av*sqrt(d*dp)</pre>
<p>It is approximate: where <code>dp</code> is much smaller than <code>dp_nom</code> the opening is too large; set <code>b</code> smaller there. Give it the flow coefficient and the characteristic of that valve. The output is not limited to 0 ... 1.</p>
</html>"));
end getOpening_ValveIncompressible;
