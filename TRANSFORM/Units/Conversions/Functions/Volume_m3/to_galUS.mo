within TRANSFORM.Units.Conversions.Functions.Volume_m3;
function to_galUS "Volume: [m3] -> [galUS]"
  extends BaseClasses.to;
algorithm
  y := u/(0.00378541);
  annotation (Documentation(info="<html>
<p>Converts a volume from cubic meters to gallons: <code>y = u/0.00378541</code>. The gallon is the US liquid gallon of 231 cubic inches (0.003785411784 m3), rounded here to six digits, not the imperial gallon.</p>
</html>"));
end to_galUS;
