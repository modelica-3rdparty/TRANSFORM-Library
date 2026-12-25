within TRANSFORM.Units.Conversions.Functions.Area_m2;
function to_barn "Area: [m2] -> [b]"
  extends BaseClasses.to;
algorithm
  y := u/(1e-28);
  annotation (Documentation(info="<html>
<p>Converts an area from square meters to barns: <code>y = u*1e28</code>.</p>
</html>"));
end to_barn;
