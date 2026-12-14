within TRANSFORM.Fluid.FittingsAndResistances.BaseClasses;
partial model PartialResistancenew "Base class for flow resistances with the upstream fluid state"
  extends PartialResistanceInterface(port_a(
    m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0),
    h_outflow(start=Medium.h_default)),
    port_b(m_flow(max=if allowFlowReversal then +Modelica.Constants.inf else 0),
    h_outflow(start=Medium.h_default)));

  parameter Boolean allowFlowReversal=true
    "= true to allow flow reversal, false restricts to design direction (port_a -> port_b)"
    annotation (Dialog(tab="Assumptions"), Evaluate=true);
  parameter Boolean showName=true "= true to show the component name on the icon"
    annotation (Dialog(tab="Visualization"));

  parameter SI.MassFlowRate m_flow_start=0 "Initial mass flow rate"
    annotation (Dialog(tab="Initialization"));
  parameter SI.MassFlowRate m_flow_smooth=0.001
    "Not used; dp_smooth sets the smoothing"
    annotation (Dialog(tab="Advanced"));
  parameter SI.MassFlowRate dp_smooth=0.001
    "Pressure difference below which the two port states are blended"
    annotation (Dialog(tab="Advanced"));
  parameter SI.ReynoldsNumber Re_lam(max=Re_turb) = 2300
    "Laminar transition Reynolds number" annotation (Dialog(tab="Advanced"));
  parameter SI.ReynoldsNumber Re_turb(min=Re_lam) = 4000
    "Turbulent transition Reynolds number" annotation (Dialog(tab="Advanced"));
  Medium.ThermodynamicState state_a "State of the fluid arriving at port_a";
  Medium.ThermodynamicState state_b "State of the fluid arriving at port_b";
  Medium.ThermodynamicState state "State at the port with the higher pressure";
  SI.PressureDifference dp "Pressure drop, port_a.p - port_b.p";
  SI.MassFlowRate m_flow(start=m_flow_start) "Mass flow rate from port_a to port_b";
protected
  final parameter SI.ReynoldsNumber Re_center=0.5*(Re_lam + Re_turb)
    "Re smoothing transition center";
  final parameter SI.ReynoldsNumber Re_width=Re_turb - Re_center
    "Re smoothing transition width";
equation
  port_a.m_flow + port_b.m_flow = 0;
  dp = port_a.p - port_b.p;
  m_flow = port_a.m_flow;
  state_a = Medium.setState_phX(
    port_a.p,
    inStream(port_a.h_outflow),
    inStream(port_a.Xi_outflow));
  state_b = Medium.setState_phX(
    port_b.p,
    inStream(port_b.h_outflow),
    inStream(port_b.Xi_outflow));
  state = Medium.setSmoothState(
    dp,
    state_a,
    state_b,
    dp_smooth);
  // Stream variables balance
  port_a.h_outflow = inStream(port_b.h_outflow);
  port_b.h_outflow = inStream(port_a.h_outflow);
  port_a.Xi_outflow = inStream(port_b.Xi_outflow);
  port_b.Xi_outflow = inStream(port_a.Xi_outflow);
  port_a.C_outflow = inStream(port_b.C_outflow);
  port_b.C_outflow = inStream(port_a.C_outflow);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true,showName)),
          Bitmap(extent={{-100,60},{-60,100}},
                                             fileName="modelica://TRANSFORM/Resources/Images/Icons/Resistance_Fluid.jpg")}),
      Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the fittings with a loss coefficient: no mass or energy is stored, the enthalpy passes unchanged, and the fluid properties are those at the port with the higher pressure.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The pressure difference between the ports is the loss alone. Where the flow area changes, the static pressure also changes with the velocity; this part is not included.</li>
</ul>
</html>"));
end PartialResistancenew;
