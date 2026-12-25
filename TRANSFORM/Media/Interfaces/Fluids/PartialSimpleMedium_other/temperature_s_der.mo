within TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other;
function temperature_s_der "Time derivative of the temperature from specific entropy"
  extends Modelica.Icons.Function;
  input SpecificEntropy s "Specific entropy";
  input Real der_s "Time derivative of the specific entropy";
  output Real der_T "Time derivative of the temperature";
protected
  Temperature T=temperature_s(s) "Temperature";
algorithm
  der_T := T/specificHeatCapacityCp_T(T)*der_s;
  annotation (Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialSimpleMedium_other.temperature_s\">temperature_s</a>: <code>der_s*T/cp</code>. A tool uses it when it differentiates the temperature; a model does not call it.</p>
</html>"));
end temperature_s_der;
