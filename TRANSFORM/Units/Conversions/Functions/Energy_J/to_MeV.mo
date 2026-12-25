within TRANSFORM.Units.Conversions.Functions.Energy_J;
function to_MeV "Energy: [J] -> [MeV]"
  extends BaseClasses.to;
algorithm
  y := u*1/1.60218e-13;
  annotation (Documentation(info="<html>
<p>Converts an energy from joules to megaelectronvolts: <code>y = u/1.60218e-13</code>. One MeV is 1.602176634e-13 J, rounded here to six digits.</p>
</html>"));
end to_MeV;
