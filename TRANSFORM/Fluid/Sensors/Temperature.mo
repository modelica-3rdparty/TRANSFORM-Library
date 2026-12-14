within TRANSFORM.Fluid.Sensors;
model Temperature "Ideal one port temperature sensor"
  extends BaseClasses.PartialAbsoluteSensor;
  extends BaseClasses.PartialMultiSensor_1values(final var=T,
      redeclare replaceable function iconUnit =
        SItf.Conversions.Functions.Temperature_K.to_degC
      constrainedby SItf.Conversions.Functions.Temperature_K.BaseClasses.to);
  Modelica.Blocks.Interfaces.RealOutput T(
    final quantity="ThermodynamicTemperature",
    final unit="K",
    displayUnit="degC",
    min=0) "Temperature in port medium" annotation (Placement(transformation(
          extent={{100,-10},{120,10}}), iconTransformation(extent={{50,-10},{70,
            10}})));
equation
  T = Medium.temperature(Medium.setState_phX(
    port.p,
    inStream(port.h_outflow),
    inStream(port.Xi_outflow)));
  annotation (defaultComponentName="sensor_T",Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}}), graphics={
        Text(
          extent={{-30,14},{-110,-16}},
          textColor={0,0,0},
          textString="T"),
        Line(points={{0,-26},{0,-100}}, color={0,127,255})}),
                             Documentation(info="<html>
<p>Temperature of the fluid that arrives at a connection. It is a one port sensor; <a href=\"modelica://TRANSFORM.Fluid.Sensors\">Sensors</a> compares the kinds.</p>
</html>"));
end Temperature;
