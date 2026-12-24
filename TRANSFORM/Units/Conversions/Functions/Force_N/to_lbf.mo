within TRANSFORM.Units.Conversions.Functions.Force_N;
function to_lbf "Force: [N] -> [lbf]"
  extends BaseClasses.to;
algorithm
  y := u*2.20462/Modelica.Constants.g_n;
  annotation (Documentation(info="<html>
<p>Converts a force from newtons to pounds-force: <code>y = u*2.20462/g_n</code>. A pound-force is the weight of one avoirdupois pound at the standard gravity <code>g_n</code> = 9.80665 m/s2, 4.448222 N; here with 2.20462 pounds in a kilogram, rounded to six digits.</p>
</html>"));
end to_lbf;
