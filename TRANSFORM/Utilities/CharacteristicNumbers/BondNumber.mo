within TRANSFORM.Utilities.CharacteristicNumbers;
function BondNumber "Bond number, gravitational over surface tension forces"
  extends Modelica.Icons.Function;
  input SI.Acceleration g_n "Gravitational acceleration";
  input SI.Density rho_l "Liquid density";
  input SI.Density rho_v "Vapor density";
  input SI.Length L "Characteristic length";
  input SI.SurfaceTension sigma "Surface tension";
  output SItf.NonDim Bo "Bond number";
algorithm
  Bo := g_n.*(rho_l-rho_v).*L.*L./sigma;
  annotation (Documentation(info="<html>
<p>Ratio of gravitational to surface tension forces: <code>Bo = g_n*(rho_l - rho_v)*L^2/sigma</code></p>
</html>"));
end BondNumber;
