within TRANSFORM.Controls;
model TankLevelControl "On-off control of the flow out of a tank"
  extends Modelica.Blocks.Interfaces.SO;
  parameter SI.Length level_max "Level above which the drain becomes active";
  parameter SI.Length level_min "Level below which the drain stops";
  input SI.Length level "Liquid level in the tank"
    annotation (Dialog(group="Inputs"));
  input Real drainRate_active "Output while the drain is active"
    annotation (Dialog(group="Inputs"));
  input Real drainRate_nonActive=0
    "Output while the drain is not active"
    annotation (Dialog(group="Inputs"));
  Modelica.Blocks.Logical.Hysteresis hysteresis(uLow=level_min, uHigh=level_max) "= true while the drain is active"
    annotation (Placement(transformation(extent={{-30,-10},{-10,10}})));
  Modelica.Blocks.Logical.Switch switch "Selects the drain rate"
    annotation (Placement(transformation(extent={{10,-10},{30,10}})));
equation
  hysteresis.u = level;
  switch.u1 = drainRate_active;
  switch.u3 = drainRate_nonActive;
  connect(hysteresis.y, switch.u2)
    annotation (Line(points={{-9,0},{8,0}},    color={255,0,255}));
  connect(switch.y, y)
    annotation (Line(points={{31,0},{110,0}},color={0,0,127}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>On-off control that drains a tank: the output changes to <code>drainRate_active</code> when the level rises above <code>level_max</code> and back to <code>drainRate_nonActive</code> when it falls below <code>level_min</code>. If the run starts with the level between the two, the drain is not active.</p>
</html>"));
end TankLevelControl;
