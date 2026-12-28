within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions;
function propertyTemperature "Temperature for a call of the medium, moved a little where the tables for water or for R134a stop the run"
  extends TRANSFORM.Icons.Function;
  import IF97 = Modelica.Media.Water.IF97_Utilities.BaseIF97;
  input SI.AbsolutePressure p "Pressure";
  input SI.Temperature T "Temperature";
  input Boolean isR134a=false "= true for Modelica.Media.R134a, which gives no state for a pressure and a temperature within 1 K of saturation";
  output SI.Temperature T_call "Temperature to use with the pressure";
protected
  SI.Temperature T_23=0 "Boundary between the regions 2 and 3 of IAPWS-IF97";
  SI.Temperature T_sat=0 "Saturation temperature of water";
  SI.Temperature T_wet "Temperature after the shift at saturation";
algorithm
  if isR134a and p <= Modelica.Media.R134a.R134aData.data.PCRIT + 1000 then
    T_sat := Modelica.Media.R134a.R134a_ph.saturationTemperature(p);
    T_call := if T >= T_sat and T < T_sat + 1.001 then T_sat + 1.001 elseif T < T_sat and T > T_sat - 1.001 then T_sat - 1.001 else T;
    return;
  end if;
  T_wet := T;
  if p > IF97.data.PLIMIT4A and p < IF97.data.PCRIT then
    T_sat := IF97.Basic.tsat(p);
    T_wet := if T > T_sat - 0.01 and T < T_sat then T_sat - 0.01 elseif T >= T_sat and T < T_sat + 0.03 then T_sat + 0.03 else T;
  end if;
  T_call := if p > 19e6 and p < 100e6 and T_wet >= IF97.data.TLIMIT1 and T_wet < IF97.data.TLIMIT1 + 0.02 then IF97.data.TLIMIT1 - 1e-6 else T_wet;
  if p > IF97.data.PLIMIT4A and p < 100e6 then
    T_23 := IF97.Regions.boundary23ofp(p);
    if T_wet > max(T_23 - 0.02, T_sat) and T_wet <= T_23 then
      T_call := T_23 + 1e-6;
    end if;
  end if;
  annotation (Inline=false, LateInline=false, derivative=propertyTemperature_der, Documentation(info="<html>
<p>Use it where a state is set from the pressure and a temperature that is not that of the fluid, for example that of a wall or of a film.</p>
<p>The water of the Modelica Standard Library looks for the density by iteration in a range above 165 bar around saturation and the critical point. Within a few hundredths of a kelvin of saturation, of the upper boundary of that range and of its lower one, 350 &deg;C, the iteration can fail, and the run stops. The function moves such a temperature out of these bands, by at most 0.05 K. All other temperatures stay as they are. It does the same for every medium.</p>
<p><code>Modelica.Media.R134a</code> gives no state for a pressure and a temperature within 1 K of saturation. With <code>isR134a = true</code> such a temperature moves to 1.001 K from saturation, on the side where it is; at saturation to that of the vapor.</p>
</html>"));
end propertyTemperature;
