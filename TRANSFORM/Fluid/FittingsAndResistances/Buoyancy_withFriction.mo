within TRANSFORM.Fluid.FittingsAndResistances;
model Buoyancy_withFriction "Buoyancy-driven flow model, calculated friction factor"
  extends BaseClasses.PartialResistancenew;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  input SI.Length dimension = 1 "Characteristic dimension" annotation(Dialog(group="Inputs"));
  input SI.Length length = 1 "Characteristic length" annotation(Dialog(group="Inputs"));
  input SI.Angle angle = 0 "Angle from the horizontal (-pi/2 < x < pi/2)" annotation(Dialog(group="Inputs"));
  input SItf.NonDim K = 0 "Minor loss coefficient" annotation(Dialog(group="Inputs"));
  input SI.Length roughness = 2.5e-5 "Average height of surface asperities" annotation(Dialog(group="Inputs"));
  input SI.Acceleration g_n = systemTF.g_n "Gravitational acceleration, from systemTF unless set here" annotation(Dialog(group="Inputs"));
  SI.Length dheight = length*sin(angle) "Height(port_b) - Height(port_a)";
  SI.Density d_delta = Medium.density(state_b)-Medium.density(state_a) "Density at port_b minus density at port_a";
  SI.ReynoldsNumber Re "Reynolds number";
  SI.Velocity v "Velocity";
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
  (fRe2/Re^2*length/dimension + K)*0.5*Medium.density(state)*v^2 = g_n*dheight*d_delta;
  v = abs(m_flow)/(Medium.density(state)*0.25*Modelica.Constants.pi*dimension^2);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Rectangle(
          extent={{-80,60},{80,-60}},
          lineColor={28,108,200},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid)}),                      Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Buoyancy_withFriction;
