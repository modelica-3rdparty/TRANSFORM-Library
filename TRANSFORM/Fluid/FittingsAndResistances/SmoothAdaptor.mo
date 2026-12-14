within TRANSFORM.Fluid.FittingsAndResistances;
model SmoothAdaptor
  "Gradual (conical) circular adaptor between two diameters (diffuser/confuser minor loss)"
  extends TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistancenew;
  input SI.Length dimensions_ab[2]={0.01,0.02}
    "Pipe inner diameters at {port_a,port_b}"
    annotation (Dialog(group="Inputs"));
  parameter SI.Angle angle(displayUnit="deg") = 15*Modelica.Constants.pi/180
    "Cone half-angle (divergence/convergence half-angle)";
  input SI.Length roughness=0 "Average height of surface asperities"
    annotation (Dialog(group="Inputs"));
  SI.ReynoldsNumber Re "Reynolds number (referenced to the smaller section)";
  SItf.NonDim K_ab "Minor loss coefficient if flow a->b";
  SItf.NonDim K_ba "Minor loss coefficient if flow b->a";
  SItf.NonDim K "Minor loss coefficient";
  SI.Velocity v_a "Velocity at port_a";
  SI.Velocity v_b "Velocity at port_b";
  SI.Area crossAreas[2]=0.25*Modelica.Constants.pi*dimensions_ab .*
      dimensions_ab "Cross-sectional area at {port_a,port_b}";
  Real crossAreaRatio=crossAreas[1]/crossAreas[2]
    "Ratio of crossArea_a/crossArea_b";
protected
  SI.Angle angle_total=2*angle "Total included cone angle";
equation
  Re = 4.0*abs(m_flow)/(Modelica.Constants.pi*sqrt(4*min(crossAreas)/
    Modelica.Constants.pi)*Medium.dynamicViscosity(state));
  K = smooth(0, noEvent(if m_flow >= 0 then K_ab else -K_ba));
  dp = K*m_flow^2/(2*Medium.density(state)*min(crossAreas)^2);
  // Flow a->b is a contraction (confuser) when port_a is larger, else an expansion (diffuser).
  K_ab = TRANSFORM.Math.spliceTanh(
    ClosureRelations.PressureLoss.Functions.Diffusers.K_conicalConfuser(
      crossAreas,
      Re,
      angle_total,
      roughness,
      Re_lam,
      Re_turb),
    ClosureRelations.PressureLoss.Functions.Diffusers.K_conicalDiffuser(
      crossAreas,
      Re,
      angle_total,
      roughness,
      Re_lam,
      Re_turb),
    crossAreaRatio - 1.0,
    0.01);
  K_ba = TRANSFORM.Math.spliceTanh(
    ClosureRelations.PressureLoss.Functions.Diffusers.K_conicalDiffuser(
      crossAreas,
      Re,
      angle_total,
      roughness,
      Re_lam,
      Re_turb),
    ClosureRelations.PressureLoss.Functions.Diffusers.K_conicalConfuser(
      crossAreas,
      Re,
      angle_total,
      roughness,
      Re_lam,
      Re_turb),
    crossAreaRatio - 1.0,
    0.01);
  v_a = abs(m_flow)/(Medium.density(state)*crossAreas[1]);
  v_b = abs(m_flow)/(Medium.density(state)*crossAreas[2]);
  annotation (
    defaultComponentName="adaptor",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Polygon(
          points={{-46,20},{44,40},{44,-40},{-46,-20},{-46,20}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,127,255})}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Loss in a cone between two round pipes: a gradual expansion for flow toward the larger diameter, a gradual contraction for flow toward the smaller one. In turbulent flow, an expansion with a total cone angle above about 40&deg; loses about as much as the sudden one of <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.SharpEdgedAdaptor\">SharpEdgedAdaptor</a>, or more. What <code>dp</code> leaves out at a change of area is on <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistancenew\">BaseClasses.PartialResistancenew</a>.</p>
<h4>Equations</h4>
<p><code>dp = K*m_flow^2/(2*rho*A^2)</code>, where <code>A</code> is the smaller of the two flow areas. The cone is <code>|d_b - d_a|/(2*tan(angle))</code> long, with the <b>half</b> angle <code>angle</code>.</p>
<h4>References</h4>
<p>[Rennels2012] Rennels, D. C. and Hudson, H. M. <i>Pipe Flow: A Practical and Comprehensive Guide</i>. Wiley, 2012.</p>
<p>Cross-checked against: Bell, C. <i>fluids</i>, <code>fluids.fittings.diffuser_conical</code> and <code>contraction_conical</code> (method \"Rennels\").</p>
</html>"));
end SmoothAdaptor;
