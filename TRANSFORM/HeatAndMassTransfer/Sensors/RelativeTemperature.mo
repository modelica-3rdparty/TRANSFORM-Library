within TRANSFORM.HeatAndMassTransfer.Sensors;
model RelativeTemperature "Ideal relative temperature sensor"
  extends BaseClasses.PartialRelativeSensor;
  extends BaseClasses.PartialRelativeIcon_withValueIndicator(final var=T_rel,
      redeclare replaceable function iconUnit =
        SItf.Conversions.Functions.TemperatureDifference_dK.to_degCorK_diff
      constrainedby SItf.Conversions.Functions.TemperatureDifference_dK.BaseClasses.to);
  Modelica.Blocks.Interfaces.RealOutput T_rel(final quantity="ThermodynamicTemperature",
                                              final unit = "K", displayUnit = "K")
    "Relative temperature signal"                                                                               annotation (Placement(
        transformation(
        origin={0,-90},
        extent={{10,-10},{-10,10}},
        rotation=90), iconTransformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,50})));
equation
  // Relative temperature
  T_rel = port_a.T - port_b.T;
  annotation (
    Icon(graphics={
        Line(points={{0,40},{0,28}},   color={0,0,127}),
        Text(
          extent={{-12,64},{-130,34}},
          textColor={0,0,0},
          textString="T_rel"),
          Text(extent={{-60,-50},{60,-22}}, textString=DynamicSelect("0.0",
              String(y, format="1." + String(precision) + "f"))),
        Line(points={{-100,0},{-70,0}}, color={191,0,0}),
        Line(points={{70,0},{100,0}}, color={191,0,0}),
        Text(
          extent={{-104,44},{-64,4}},
          textColor={0,0,0},
          textString="+"),
        Text(
          extent={{64,44},{104,4}},
          textColor={0,0,0},
          textString="–")}),
    Documentation(info="<html>
<p>Ideal sensor for the temperature difference <code>port_a.T - port_b.T</code>, in K. It takes no heat: connect it beside the path of the heat, not into it.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/Sensors/RelativeTemperature.html\">Heat boundaries, joints and sensors</a> (web page).</p>
</html>"));
end RelativeTemperature;
