within TRANSFORM.Fluid.FittingsAndResistances;
model Elbow
  "Smooth circular pipe bend / elbow (minor loss, local + arc friction)"
  extends TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistancenew;
  input SI.Length dimension=0.05 "Pipe inner diameter"
    annotation (Dialog(group="Inputs"));
  input SI.Length radius=1.5*dimension
    "Bend radius of curvature (to the pipe centerline)"
    annotation (Dialog(group="Inputs"));
  parameter SI.Angle angle(displayUnit="deg") = Modelica.Constants.pi/2
    "Bend deflection (turning) angle";
  input SI.Length roughness=0 "Average height of surface asperities"
    annotation (Dialog(group="Inputs"));
  SI.ReynoldsNumber Re "Reynolds number";
  SItf.NonDim K "Minor loss coefficient";
  SI.Velocity v "Velocity in the pipe";
  SI.Area crossArea=0.25*Modelica.Constants.pi*dimension^2
    "Pipe cross-sectional area";
protected
  SItf.NonDim K_signed "Signed minor loss coefficient";
equation
  Re = 4.0*abs(m_flow)/(Modelica.Constants.pi*dimension*Medium.dynamicViscosity(
    state));
  K = ClosureRelations.PressureLoss.Functions.Bends.K_smoothBend(
    dimension,
    radius,
    angle,
    Re,
    roughness,
    Re_lam,
    Re_turb);
  K_signed = smooth(0, noEvent(if m_flow >= 0 then K else -K));
  dp = K_signed*m_flow^2/(2*Medium.density(state)*crossArea^2);
  v = abs(m_flow)/(Medium.density(state)*crossArea);
  annotation (
    defaultComponentName="elbow",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Polygon(
          points={{-46,26},{-46,30},{-36,30},{24,30},{24,-34},{24,-40},{20,-40},
              {-12,-40},{-16,-40},{-16,-30},{-16,-10},{-36,-10},{-46,-10},{-46,
              -6},{-46,26}},
          lineColor={0,0,0},
          smooth=Smooth.Bezier,
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid)}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Loss of a smooth round pipe bend in turbulent flow. <code>K</code> includes the wall friction along the bend, so leave the bend out of the length of the neighboring pipes.</p>
<h4>Equations</h4>
<p><code>dp = K*m_flow^2/(2*rho*A^2)</code>, with the flow area <code>A</code> of the pipe. <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.Bends.K_smoothBend\">K_smoothBend</a> is the correlation of [Rennels2012] for wall friction, turning and secondary flow.</p>
<h4>References</h4>
<p>[Rennels2012] Rennels, D. C. and Hudson, H. M. <i>Pipe Flow: A Practical and Comprehensive Guide</i>. Wiley, 2012.</p>
<p>Cross-checked against: Bell, C. <i>fluids</i>, <code>fluids.fittings.bend_rounded</code> (method \"Rennels\").</p>
</html>"));
end Elbow;
