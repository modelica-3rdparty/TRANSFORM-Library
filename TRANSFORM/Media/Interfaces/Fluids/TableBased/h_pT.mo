within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function h_pT "Compute specific enthalpy from pressure and temperature"
  import Modelica.Units.Conversions.to_degC;
  extends Modelica.Icons.Function;
  input SI.Pressure p "Pressure";
  input SI.Temperature T "Temperature";
  input Boolean densityOfT = false "Include or neglect density derivative dependence of enthalpy";
  output SI.SpecificEnthalpy h "Specific enthalpy at p, T";
algorithm
  h := h0 + Polynomials.integralValue(
      poly_Cp,
      if TinK then T else to_degC(T),
      if TinK then T0 else to_degC(T0)) + (p - reference_p)/
    Polynomials.evaluate(poly_rho, if TinK then T else to_degC(T))*(if
    densityOfT then (1 + T/Polynomials.evaluate(poly_rho, if TinK then T
     else to_degC(T))*Polynomials.derivativeValue(poly_rho, if TinK then T
     else to_degC(T))) else 1.0);
 annotation(smoothOrder=2,
    Documentation(info="<html>
<p>Specific enthalpy as a function of pressure and temperature: <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased.h_T\">h_T</a> plus the effect of pressure on a liquid,</p>
<p><code>(p - reference_p)/d*(1 + T/d*dd_dT)</code>, with the density <code>d</code> at <code>T</code> and its slope <code>dd_dT</code>.</p>
<p>The bracket is left out, that is, set to 1, unless <code>densityOfT = true</code>. The medium must supply the tables of density and heat capacity.</p>
</html>"));
end h_pT;
