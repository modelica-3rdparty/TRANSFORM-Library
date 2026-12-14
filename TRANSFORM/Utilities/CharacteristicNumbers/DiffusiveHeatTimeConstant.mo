within TRANSFORM.Utilities.CharacteristicNumbers;
function DiffusiveHeatTimeConstant
  "Time constant of heat conduction over a distance"
  extends Modelica.Icons.Function;
  input SI.ThermalDiffusivity alpha_d "Thermal diffusivity";
  input SI.Length L "Distance to penetrate";
  output SI.Time tau "Diffusive heat transfer time constant";
algorithm
  tau :=0.25*L^2/alpha_d;
  annotation (Documentation(info="<html>
<p>Approximate time for a thermal wave to penetrate the distance <code>L</code>: <code>tau = L^2/(4*alpha_d)</code></p>
</html>"));
end DiffusiveHeatTimeConstant;
