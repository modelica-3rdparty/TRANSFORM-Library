within TRANSFORM.Obsolete.Utilities.CharacteristicNumbers;
function GrashofNumber "Returns the Jakob number, not a Grashof number"
  extends Modelica.Icons.Function;
  input SI.Length x "Not used";
  input SI.PrandtlNumber Pr "Not used";
  input SI.Temperature T_wall "Not used";
  input SI.SpecificHeatCapacity cp "Specific heat capacity";
  input SI.Temperature Ts "Surface temperature";
  input SI.Temperature Tsat "Saturation temperature";
  input SI.SpecificEnthalpy h_fg "Latent heat of vaporization";
  output SItf.NonDim Ja "Jakob number";
algorithm
  Ja := cp.*abs(Ts-Tsat)./h_fg;
  annotation (Documentation(info="<html>
<p>Returns the Jakob number <code>cp*abs(Ts - Tsat)/h_fg</code>, as <a href=\"modelica://TRANSFORM.Utilities.CharacteristicNumbers.JakobNumber\">JakobNumber</a> does. Its inputs hold neither the expansion coefficient nor the viscosity that a Grashof number needs; <a href=\"modelica://TRANSFORM.Utilities.CharacteristicNumbers.GrashofNumber_buoyancy\">GrashofNumber_buoyancy</a> has them.</p>
</html>"));
end GrashofNumber;
