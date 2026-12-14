within TRANSFORM.Fluid.FittingsAndResistances;
model Entrance
  "Pipe entrance loss from a large plenum/reservoir into a pipe (minor loss)"
  extends TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistancenew;
  input SI.Length dimension=0.05 "Pipe inner diameter"
    annotation (Dialog(group="Inputs"));
  input SItf.NonDim K=0.5 "Entrance loss coefficient (ref. pipe velocity)"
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
    defaultComponentName="entrance",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{0,30},{90,-30}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,127,255}),
        Polygon(
          points={{0,30},{-60,80},{-60,-80},{0,-30},{0,30}},
          lineColor={0,0,0},
          fillColor={207,207,207},
          fillPattern=FillPattern.Solid)}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Loss where fluid enters a pipe from a large vessel, with <code>port_a</code> on the vessel side. <code>dp = K*m_flow^2/(2*rho*A^2)</code>, with the flow area <code>A</code> of the pipe. Typical values of <code>K</code>:</p>
<ul>
<li>sharp-edged (flush): 0.5 [Idelchik], 0.57 [Rennels2012];</li>
<li>slightly rounded: 0.2 to 0.25; well rounded or bellmouth: 0.03 to 0.05;</li>
<li>re-entrant (Borda, protruding): 0.78 to 1.0;</li>
<li>beveled (45&deg;, moderate): 0.2 to 0.3.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The same <code>K</code> is used at reversed flow. The fluid then leaves the pipe, which usually has the higher loss of an <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.Exit\">Exit</a>.</li>
</ul>
<h4>References</h4>
<p>[Idelchik] Idelchik, I. E. <i>Handbook of Hydraulic Resistance</i>. Begell House.</p>
<p>[Rennels2012] Rennels, D. C. and Hudson, H. M. <i>Pipe Flow: A Practical and Comprehensive Guide</i>. Wiley, 2012.</p>
</html>"));
end Entrance;
