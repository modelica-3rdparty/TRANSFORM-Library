within TRANSFORM.Fluid.Sensors;
model RelativePressure "Ideal relative pressure sensor"
  extends BaseClasses.PartialRelativeSensor;
  extends BaseClasses.PartialMultiSensor_1values(final var=p_rel,
      redeclare replaceable function iconUnit =
        SItf.Conversions.Functions.Pressure_Pa.to_Pa
      constrainedby SItf.Conversions.Functions.Pressure_Pa.BaseClasses.to);
  Modelica.Blocks.Interfaces.RealOutput p_rel(final quantity="Pressure",
                                              final unit="Pa",
                                              displayUnit="bar")
    "Relative pressure signal" annotation (Placement(transformation(
        origin={0,110},
        extent={{-10,-10},{10,10}},
        rotation=90), iconTransformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,36})));
equation
  // Relative pressure
  p_rel = port_a.p - port_b.p;
  annotation (
    Icon(graphics={
        Text(
          extent={{114,62},{-12,32}},
          textColor={0,0,0},
          textString="p_rel"),
        Line(points={{-100,0},{-50,0}}, color={0,128,255}),
        Line(points={{50,0},{100,0}}, color={0,128,255}),
        Text(
          extent={{-104,44},{-64,4}},
          textColor={0,0,0},
          textString="+"),
        Text(
          extent={{64,44},{104,4}},
          textColor={0,0,0},
          textString="–")}),
    Documentation(info="<html>
<p>Pressure at <code>port_a</code> minus the pressure at <code>port_b</code>. It is a relative sensor; <a href=\"modelica://TRANSFORM.Fluid.Sensors\">Sensors</a> compares the kinds.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Sensors/RelativePressure.html\">Fluid sensors</a> (web page).</p>
</html>"));
end RelativePressure;
