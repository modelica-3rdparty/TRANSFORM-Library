within TRANSFORM.Fluid.Sensors.BaseClasses;
model PartialRelativeSensor
  "Base model of a sensor for the difference between two ports"
  extends TRANSFORM.Fluid.Interfaces.Records.Medium_fluid;
  parameter Boolean allowFlowReversal=true
    "Not used: no fluid passes a port of this sensor"
    annotation (Dialog(tab="Assumptions"), Evaluate=true);
  parameter Boolean showName=true "= true to show the component name on the icon"
    annotation (Dialog(tab="Visualization"));
  // min=0 leaves a port out of the mixing at a node. It is right here, where the flow is always zero:
  // without it the default values below enter the mixture that others see when no fluid flows.
  // A port that carries flow must not have it, or fluid that comes out of the port is not mixed.
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(
    redeclare package Medium = Medium,
    m_flow(min=0),
    h_outflow(start=Medium.h_default))
    "Fluid connector a (positive design flow direction is from port_a to port_b)"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}}, rotation=
           0)));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(
    redeclare package Medium = Medium,
    m_flow(min=0),
    h_outflow(start=Medium.h_default))
    "Fluid connector b (positive design flow direction is from port_a to port_b)"
    annotation (Placement(transformation(extent={{110,-10},{90,10}}, rotation=0),
        iconTransformation(extent={{110,-10},{90,10}})));
equation
  // Zero flow equations for connectors
  port_a.m_flow = 0;
  port_b.m_flow = 0;
  // No contribution of specific quantities
  port_a.h_outflow = Medium.h_default;
  port_b.h_outflow = Medium.h_default;
  port_a.Xi_outflow = Medium.X_default[1:Medium.nXi];
  port_b.Xi_outflow = Medium.X_default[1:Medium.nXi];
  port_a.C_outflow  = zeros(Medium.nC);
  port_b.C_outflow  = zeros(Medium.nC);
 annotation (Icon(graphics={
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName))}),
    Documentation(info="<html>
<p>Base of the sensors for the difference between two connections: neither port takes any flow. Read what arrives at each port through <code>inStream</code>.</p>
</html>"));
end PartialRelativeSensor;
