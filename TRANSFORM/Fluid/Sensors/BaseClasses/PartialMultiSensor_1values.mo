within TRANSFORM.Fluid.Sensors.BaseClasses;
partial model PartialMultiSensor_1values "Base icon of a sensor with one value"
  extends TRANSFORM.Icons.MultiSensor_1values;
  parameter Integer precision(min=0) = 0 "# of decimals displayed";
  replaceable function iconUnit =
      SItf.Conversions.Functions.BaseClasses.PartialConversion
    "Unit of the value on the icon" annotation (choicesAllMatching=true);
  input Real var "Value shown on the icon" annotation(Dialog(group="Inputs"));
  Real y = iconUnit(var) "Value of var in the unit of the icon";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={Text(
            extent={{-50,-16},{50,14}},  textString=DynamicSelect("0.0", String(
               y, format="1." + String(precision) + "f")))}),   Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialMultiSensor_1values;
