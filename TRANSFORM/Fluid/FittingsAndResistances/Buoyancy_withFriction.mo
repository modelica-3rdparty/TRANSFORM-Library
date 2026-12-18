within TRANSFORM.Fluid.FittingsAndResistances;
model Buoyancy_withFriction "Buoyancy-driven flow model, calculated friction factor"
  extends BaseClasses.PartialResistancenew;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  input SI.Length dimension = 1 "Characteristic dimension" annotation(Dialog(group="Inputs"));
  input SI.Length length = 1 "Characteristic length" annotation(Dialog(group="Inputs"));
  input SI.Angle angle = 0 "Angle from the horizontal (-pi/2 < x < pi/2)" annotation(Dialog(group="Inputs"));
  input SItf.NonDim K = 0 "Minor loss coefficient" annotation(Dialog(group="Inputs"));
  input SI.Length roughness = 2.5e-5 "Average height of surface asperities" annotation(Dialog(group="Inputs"));
  input SI.Acceleration g_n = systemTF.g_n "Gravitational acceleration" annotation(Dialog(group="Inputs"));
  SI.Length dheight = length*sin(angle) "Height(port_b) - Height(port_a)";
  SI.Density d_delta(min=-Modelica.Constants.inf) = Medium.density(state_b)-Medium.density(state_a) "Density at port_b minus density at port_a";
  SI.ReynoldsNumber Re "Reynolds number";
  SI.Velocity v "Velocity, positive from port_a to port_b";
  Real fRe2_lam "Laminar friction factor*Re^2";
  Real fRe2_turb "Turbulent friction factor*Re^2";
  Real fRe2 "Friction factor*Re^2";
equation
  Re = 4.0*abs(m_flow)/(Modelica.Constants.pi*dimension*Medium.dynamicViscosity(state));
  fRe2_lam =
    TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.fRe2_Laminar_Local_Developed_Circular(
    Re);
  fRe2_turb =
    TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.fRe2_Turbulent_Local_Developed_SwameeJain(
    Re,
    dimension,
    roughness);
  fRe2 = TRANSFORM.Math.spliceTanh(
    fRe2_turb,
    fRe2_lam,
    Re - Re_center,
    Re_width);
  // Friction written with f*Re^2, as in the pipes, so that zero flow does not divide by zero
  0.5*fRe2*length*Medium.dynamicViscosity(state)^2/(dimension^3*Medium.density(state))*noEvent(if m_flow >= 0 then 1 else -1)
    + 0.5*K*Medium.density(state)*v*abs(v) = g_n*dheight*d_delta;
  v = m_flow/(Medium.density(state)*0.25*Modelica.Constants.pi*dimension^2);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Rectangle(
          extent={{-80,60},{80,-60}},
          lineColor={28,108,200},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid)}),                      Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Flow through an inclined passage that is driven only by the density difference between its ends, with the friction factor of a round pipe computed from the Reynolds number. The pressures at the ports do not drive it. The flow goes from <code>port_a</code> to <code>port_b</code> when <code>dheight*(d_b - d_a)</code> is positive, and the other way when it is negative.</p>
<h4>Equations</h4>
<p><code>(f*length/dimension + K)*v*|v|/2 = g_n*dheight*(d_b - d_a)/d</code>, with the velocity <code>v</code> (positive from <code>port_a</code> to <code>port_b</code>), the density <code>d</code> of the moving fluid and the friction factor <code>f</code>: laminar below <code>Re_lam</code>, Swamee-Jain above <code>Re_turb</code>, blended between. The friction term is written with <code>f*Re^2</code>, so it stays finite at zero flow.</p>
</html>"));
end Buoyancy_withFriction;
