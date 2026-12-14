within TRANSFORM.Fluid.FittingsAndResistances;
model MiterBend
  "Single-joint mitered (sharp) pipe bend (minor loss)"
  extends TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistancenew;
  input SI.Length dimension=0.05 "Pipe inner diameter"
    annotation (Dialog(group="Inputs"));
  parameter SI.Angle angle(displayUnit="deg") = Modelica.Constants.pi/2
    "Bend deflection (turning) angle";
  SItf.NonDim K "Minor loss coefficient";
  SI.Velocity v "Velocity in the pipe";
  SI.Area crossArea=0.25*Modelica.Constants.pi*dimension^2
    "Pipe cross-sectional area";
protected
  SItf.NonDim K_signed "Signed minor loss coefficient";
equation
  K = ClosureRelations.PressureLoss.Functions.Bends.K_miterBend(angle);
  K_signed = smooth(0, noEvent(if m_flow >= 0 then K else -K));
  dp = K_signed*m_flow^2/(2*Medium.density(state)*crossArea^2);
  v = abs(m_flow)/(Medium.density(state)*crossArea);
  annotation (
    defaultComponentName="miter",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Polygon(
          points={{-80,-12},{-16,-12},{14,40},{40,40},{-2,-32},{-2,-12},{-80,-12}},
          lineColor={0,0,0},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid)}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Loss of a round pipe that turns at one sharp joint. From 90&deg; on it is several times the loss of the smooth bend of <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.Elbow\">Elbow</a>; for small angles the two are similar.</p>
<h4>Equations</h4>
<p><code>dp = K*m_flow^2/(2*rho*A^2)</code>, with the flow area <code>A</code> of the pipe and <code>K = 0.42*sin(angle/2) + 2.56*sin(angle/2)^3</code> [Rennels2012], valid to about 150&deg;.</p>
<h4>References</h4>
<p>[Rennels2012] Rennels, D. C. and Hudson, H. M. <i>Pipe Flow: A Practical and Comprehensive Guide</i>. Wiley, 2012.</p>
</html>"));
end MiterBend;
