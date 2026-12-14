within TRANSFORM.Electrical.Sensors.BaseClasses;
partial model PartialRotationIcon_withValueIndicator "Base model of a sensor that shows its value on the icon"
  extends TRANSFORM.Icons.RotationalSensor;
  parameter Integer precision(min=0) = 0 "# of decimals displayed";
  replaceable function iconUnit =
      SItf.Conversions.Functions.BaseClasses.PartialConversion
    "Unit of the value on the icon" annotation (choicesAllMatching=true);
  input Real var "Value shown on the icon" annotation(Dialog(group="Inputs"));
  Real y = iconUnit(var) "Value of var in the unit of the icon";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={Text(
            extent={{-60,-50},{60,-22}}, textString=DynamicSelect("0.0", String(
               y, format="1." + String(precision) + "f")))}), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialRotationIcon_withValueIndicator;
