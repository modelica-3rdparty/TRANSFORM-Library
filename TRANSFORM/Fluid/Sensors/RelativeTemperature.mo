within TRANSFORM.Fluid.Sensors;
model RelativeTemperature "Ideal relative temperature sensor"
  extends BaseClasses.PartialRelativeSensor;
  extends BaseClasses.PartialMultiSensor_1values(final var=T_rel, redeclare replaceable function iconUnit =
        SItf.Conversions.Functions.TemperatureDifference_dK.to_degCorK_diff
      constrainedby SItf.Conversions.Functions.TemperatureDifference_dK.BaseClasses.to);
  Modelica.Blocks.Interfaces.RealOutput T_rel(final quantity="ThermodynamicTemperature",
                                              final unit = "K", displayUnit = "K")
    "Relative temperature signal"                                                                               annotation (Placement(
        transformation(
        origin={0,110},
        extent={{-10,-10},{10,10}},
        rotation=90), iconTransformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,36})));
  parameter Boolean refPort_a = true "= true for T_rel = port_a.T - port_b.T, false for port_b.T - port_a.T";
equation
  // Relative temperature
  if refPort_a then
    T_rel = Medium.temperature(Medium.setState_phX(port_a.p, inStream(port_a.h_outflow), inStream(port_a.Xi_outflow))) -
            Medium.temperature(Medium.setState_phX(port_b.p, inStream(port_b.h_outflow), inStream(port_b.Xi_outflow)));
  else
    T_rel = Medium.temperature(Medium.setState_phX(port_b.p, inStream(port_b.h_outflow), inStream(port_b.Xi_outflow))) -
            Medium.temperature(Medium.setState_phX(port_a.p, inStream(port_a.h_outflow), inStream(port_a.Xi_outflow)));
  end if;
  annotation (
    Icon(graphics={
        Text(
          extent={{110,62},{-8,32}},
          textColor={0,0,0},
          textString="T_rel"),
        Line(points={{-100,0},{-50,0}}, color={0,128,255}),
        Line(points={{50,0},{100,0}}, color={0,128,255}),
        Text(
          extent={{-104,44},{-64,4}},
          textColor={0,0,0},
          textString="+",
          visible=refPort_a),
        Text(
          extent={{64,44},{104,4}},
          textColor={0,0,0},
          textString="–",
          visible=refPort_a),
        Text(
          extent={{-104,44},{-64,4}},
          textColor={0,0,0},
          textString="–",
          visible=not refPort_a),
        Text(
          extent={{64,44},{104,4}},
          textColor={0,0,0},
          textString="+",
          visible=not refPort_a)}),
    Documentation(info="<html>
<p>Difference between the temperatures of the fluids that arrive at two connections. <code>refPort_a</code> sets its sign. It is a relative sensor; <a href=\"modelica://TRANSFORM.Fluid.Sensors\">Sensors</a> compares the kinds.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Sensors/RelativeTemperature.html\">Fluid sensors</a> (web page).</p>
</html>"));
end RelativeTemperature;
