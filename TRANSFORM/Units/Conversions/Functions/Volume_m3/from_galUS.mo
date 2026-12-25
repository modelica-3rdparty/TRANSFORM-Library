within TRANSFORM.Units.Conversions.Functions.Volume_m3;
function from_galUS "Volume: [galUS] -> [m3]"
  extends BaseClasses.from;
algorithm
  y := u*0.00378541;
  annotation (Documentation(info="<html>
<p>Converts a volume from gallons to cubic meters: <code>y = u*0.00378541</code>. The gallon is the US liquid gallon of 231 cubic inches (0.003785411784 m3), rounded here to six digits, not the imperial gallon.</p>
</html>"));
end from_galUS;
