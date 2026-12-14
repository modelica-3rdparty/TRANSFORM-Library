within TRANSFORM.Fluid.FittingsAndResistances;
model Exit
  "Pipe exit loss from a pipe into a large plenum/reservoir (minor loss)"
  extends TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistancenew;
  input SI.Length dimension=0.05 "Pipe inner diameter"
    annotation (Dialog(group="Inputs"));
  input SItf.NonDim K=1.0 "Exit loss coefficient (ref. pipe velocity)"
    annotation (Dialog(group="Inputs"));
  SI.Velocity v "Velocity in the pipe";
  SI.Area crossArea=0.25*Modelica.Constants.pi*dimension^2 "Pipe cross-sectional area";
protected
  SItf.NonDim K_signed "Signed minor loss coefficient";
equation
  K_signed = smooth(0, noEvent(if m_flow >= 0 then K else -K));
  dp = K_signed*m_flow^2/(2*Medium.density(state)*crossArea^2);
  v = abs(m_flow)/(Medium.density(state)*crossArea);
  annotation (
    defaultComponentName="exit",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-90,30},{0,-30}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,127,255}),
        Polygon(
          points={{0,30},{60,80},{60,-80},{0,-30},{0,30}},
          lineColor={0,0,0},
          fillColor={207,207,207},
          fillPattern=FillPattern.Solid)}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Loss where a pipe ends in a large vessel, with <code>port_a</code> on the pipe side. <code>dp = K*m_flow^2/(2*rho*A^2)</code>, with the flow area <code>A</code> of the pipe. All kinetic energy of the flow is lost in the vessel, which is <code>K = 1</code>; it is slightly higher for a turbulent velocity profile and about 2 for a laminar one.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The same <code>K</code> is used at reversed flow. The fluid then enters the pipe, which usually has the lower loss of an <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.Entrance\">Entrance</a>.</li>
</ul>
<h4>References</h4>
<p>[Rennels2012] Rennels, D. C. and Hudson, H. M. <i>Pipe Flow: A Practical and Comprehensive Guide</i>. Wiley, 2012.</p>
<p>Idelchik, I. E. <i>Handbook of Hydraulic Resistance</i>. Begell House.</p>
</html>"));
end Exit;
