within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function h_T "Compute specific enthalpy from temperature"
  import Modelica.Units.Conversions.to_degC;
  extends Modelica.Icons.Function;
  input SI.Temperature T "Temperature";
  output SI.SpecificEnthalpy h "Specific enthalpy at p, T";
algorithm
  h := h0 + Polynomials.integralValue(
      poly_Cp,
      if TinK then T else to_degC(T),
      if TinK then T0 else to_degC(T0));
 annotation(derivative=h_T_der,
    Documentation(info="<html>
<p>Specific enthalpy as a function of temperature only: <code>h0</code> plus the integral of the heat capacity from <code>T0</code> to <code>T</code>. The heat capacity is the polynomial <code>poly_Cp</code> that <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased\">TableBased</a> fits to <code>tableHeatCapacity</code> of the medium. <code>TinK</code> tells whether the tables, and so the polynomials, are in K or in degrees Celsius; <code>T</code> here is always in K.</p>
<p>The effect of pressure, about <code>(p - reference_p)/d</code>, is left out. <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased.h_pT\">h_pT</a> includes it.</p>
</html>"));
end h_T;
