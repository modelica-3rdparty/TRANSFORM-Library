within TRANSFORM.Utilities.CharacteristicNumbers;
function GrashofNumber_buoyancy "Grashof number, buoyancy over viscous forces"
  extends Modelica.Icons.Function;
  input SI.Acceleration g=Modelica.Constants.g_n "Gravitational acceleration";
  input SI.CubicExpansionCoefficient beta "Isobaric expansion coefficient of the fluid";
  input SI.TemperatureDifference dT "Temperature difference between surface and fluid";
  input SI.Length L "Characteristic length, or position along the surface for the local number";
  input SI.Density rho "Density";
  input SI.DynamicViscosity mu "Dynamic viscosity";
  output SItf.NonDim Gr "Grashof number";
algorithm
  Gr := g*abs(beta*dT)*L^3*rho^2/mu^2;
  annotation (Documentation(info="<html>
<p>Has the role in natural convection that the Reynolds number has in forced convection.</p>
<ul>
<li><code>Gr = g*abs(beta*dT)*L^3*rho^2/mu^2</code>, positive for a hot and for a cold surface</li>
<li>Take the properties of the fluid at the mean of surface and fluid temperature.</li>
<li>With <code>Gr/Re^2</code> much below 1 natural convection can be neglected, much above 1 forced convection; near 1 both count.</li>
</ul>
</html>"));
end GrashofNumber_buoyancy;
