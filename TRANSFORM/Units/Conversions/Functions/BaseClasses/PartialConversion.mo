within TRANSFORM.Units.Conversions.Functions.BaseClasses;
partial function PartialConversion
  extends TRANSFORM.Icons.Function;
  input Real u "Value in the old unit";
  output Real y "Value in the new unit";
  annotation (Documentation(info="<html>
<p>Base of all unit conversion functions: one number in the old unit in, the same quantity in the new unit out.</p>
</html>"));
end PartialConversion;
