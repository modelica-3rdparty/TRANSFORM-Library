within TRANSFORM.Utilities.CharacteristicNumbers;
function KnudsenNumber "Knudsen number, distance between interactions over size"
  extends Modelica.Icons.Function;
  input SI.Length L_ms "Distance between interactions of the energy carriers";
  input SI.Length L_char "Characteristic length of the problem";
  output SItf.NonDim Kn "Knudsen number";
algorithm
  Kn := L_ms/L_char;
  annotation (Documentation(info="<html>
<p>Defined to be the length scale between interactions divided by the characteristic length scale of the problem: <code>Kn = L_ms/L_char</code>. If <code>Kn</code> is not much smaller than 1, continuum theory, and with it the temperature gradient, is not valid. This limit may be reached in micro- and nano-scale systems, where <code>L_char</code> becomes small, and in rarefied gas, where <code>L_ms</code> becomes large.</p>
</html>"));
end KnudsenNumber;
