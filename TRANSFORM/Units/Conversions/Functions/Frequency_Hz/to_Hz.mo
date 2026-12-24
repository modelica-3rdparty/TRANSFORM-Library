within TRANSFORM.Units.Conversions.Functions.Frequency_Hz;
function to_Hz "Frequency: [Hz] -> [Hz]"
  extends BaseClasses.to;
algorithm
  y := u;
  annotation (Documentation(info="<html>
<p>Returns a frequency in hertz unchanged, <code>y = u</code>, for places where a conversion has to be chosen and none is needed.</p>
</html>"));
end to_Hz;
