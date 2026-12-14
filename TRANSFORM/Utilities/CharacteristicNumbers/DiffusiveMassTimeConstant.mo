within TRANSFORM.Utilities.CharacteristicNumbers;
function DiffusiveMassTimeConstant
  "Time constant of mass diffusion over a distance"
  extends Modelica.Icons.Function;
  input SI.DiffusionCoefficient D_ab "Diffusion coefficient";
  input SI.Length L "Distance to penetrate";
  output SI.Time tau "Diffusive mass transfer time constant";
algorithm
  tau :=0.25*L^2/D_ab;
  annotation (Documentation(info="<html>
<p>Approximate time for a change in concentration to penetrate the distance <code>L</code> by diffusion: <code>tau = L^2/(4*D_ab)</code></p>
</html>"));
end DiffusiveMassTimeConstant;
