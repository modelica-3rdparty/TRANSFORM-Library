within TRANSFORM.Fluid.Sensors.BaseClasses;
partial model PartialMultiSensor_2values "Base icon of a sensor with two values"
  extends TRANSFORM.Icons.MultiSensor_2values;
  parameter Integer precision(min=0) = 0 "# of decimals displayed, first value";
  replaceable function iconUnit =
      SItf.Conversions.Functions.BaseClasses.PartialConversion
    "Unit of the first value on the icon" annotation (choicesAllMatching=true);
  input Real var "First value shown on the icon" annotation(Dialog(group="Inputs"));
  Real y = iconUnit(var) "Value of var in the unit of the icon";
  parameter Integer precision2(min=0) = 0 "# of decimals displayed, second value";
  replaceable function iconUnit2 =
      SItf.Conversions.Functions.BaseClasses.PartialConversion
    "Unit of the second value on the icon" annotation (choicesAllMatching=true);
  input Real var2 "Second value shown on the icon" annotation(Dialog(group="Inputs"));
  Real y2 = iconUnit2(var2) "Value of var2 in the unit of the icon";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={Text(
            extent={{-48,10},{52,40}},   textString=DynamicSelect("0.0", String(
               y, format="1." + String(precision) + "f"))),               Text(
            extent={{-48,-40},{52,-10}}, textString=DynamicSelect("0.0", String(
               y2, format="1." + String(precision2) + "f")))}), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialMultiSensor_2values;
