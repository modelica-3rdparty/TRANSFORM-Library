within TRANSFORM.Units.Conversions.Functions.Force_N;
function from_lbf "Force: [lbf] -> [N]"
  extends BaseClasses.from;
algorithm
  y := u*Modelica.Constants.g_n/2.20462;
  annotation (Documentation(info="<html>
<p>Converts a force from pounds-force to newtons: <code>y = u*g_n/2.20462</code>. A pound-force is the weight of one avoirdupois pound at the standard gravity <code>g_n</code> = 9.80665 m/s2, 4.448222 N; here with 2.20462 pounds in a kilogram, rounded to six digits.</p>
</html>"));
end from_lbf;
