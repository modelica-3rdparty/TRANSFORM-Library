within TRANSFORM.Utilities.CharacteristicNumbers;
function LumpedHeatTimeConstant
  "Time constant of a body with one temperature"
  extends Modelica.Icons.Function;
  input SI.ThermalResistance R "Thermal resistance between the body and its surroundings";
  input SI.HeatCapacity C "Heat capacity of the body";
  output SI.Time tau "Time constant";
algorithm
  tau := R*C;
  annotation (Documentation(info="<html>
<p>Time constant of a body with one temperature and the thermal capacitance <code>C</code> that exchanges heat through the resistance <code>R</code>: <code>tau = R*C</code></p>
</html>"));
end LumpedHeatTimeConstant;
