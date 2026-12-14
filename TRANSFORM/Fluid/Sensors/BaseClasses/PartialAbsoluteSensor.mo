within TRANSFORM.Fluid.Sensors.BaseClasses;
partial model PartialAbsoluteSensor
  "Base model of a one port sensor"
  extends TRANSFORM.Fluid.Interfaces.Records.Medium_fluid;
  parameter Boolean allowFlowReversal=true
    "= true to allow flow reversal, false restricts to design direction (port_a -> port_b)"
    annotation (Dialog(tab="Assumptions"), Evaluate=true);
  parameter Boolean showName=true "= true to show the component name on the icon"
    annotation (Dialog(tab="Visualization"));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port(
    redeclare package Medium = Medium,
    m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0),
    h_outflow(start=Medium.h_default))
    "Fluid connector"
    annotation (Placement(transformation(extent={{-10,-110},{10,-90}}, rotation=
           0), iconTransformation(extent={{-10,-110},{10,-90}})));
equation
  port.m_flow = 0;
  port.h_outflow = Medium.h_default;
  port.Xi_outflow = Medium.X_default[1:Medium.nXi];
  port.C_outflow = zeros(Medium.nC);
  annotation (Documentation(info="<html>
<p>Base of the one port sensors: its port takes no flow. To measure a property other than the pressure, read it through <code>inStream(port.h_outflow)</code>; <code>port.h_outflow</code> itself is only a fixed default value. To follow the fluid in a line through a flow reversal, build on <a href=\"modelica://TRANSFORM.Fluid.Sensors.BaseClasses.PartialTwoPortSensor\">PartialTwoPortSensor</a>.</p>
</html>"), Icon(graphics={
        Text(
          extent={{-149,112},{151,72}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName))}));
end PartialAbsoluteSensor;
