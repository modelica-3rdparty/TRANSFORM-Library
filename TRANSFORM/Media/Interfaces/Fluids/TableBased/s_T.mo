within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function s_T "Compute specific entropy"
  extends Modelica.Icons.Function;
  input Temperature T "Temperature";
  output SpecificEntropy s "Specific entropy";
protected
  constant Integer n = size(poly_Cp,1) "Number of coefficients of cp";
  Real q[n] "poly_Cp divided by T: coefficients of the quotient, then the remainder";
algorithm
  // T = 0 K lies at 0 or at T_zero on the scale of the polynomial
  q[1] := poly_Cp[1];
  for i in 2:n loop
    q[i] := poly_Cp[i] + q[i - 1]*(if TinK then 0 else Modelica.Constants.T_zero);
  end for;
  s := s0 + Polynomials.integralValue(
      q[1:n - 1],
      if TinK then T else Modelica.Units.Conversions.to_degC(T),
      if TinK then T0 else Modelica.Units.Conversions.to_degC(T0)) + Modelica.Math.log(T/T0)*q[n];
 annotation(smoothOrder=2, derivative=s_T_der,
    Documentation(info="<html>
<p>Specific entropy as a function of temperature only: <code>s0</code> plus the integral of <code>cp/T</code> from <code>T0</code> to <code>T</code>, with the temperature in K. The heat capacity <code>cp</code> is the polynomial <code>poly_Cp</code>, of any degree, that <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased\">TableBased</a> fits to <code>tableHeatCapacity</code> of the medium. The integral is exact for tables in K and for tables in degrees Celsius.</p>
<p>The effect of pressure on the entropy is left out. It is zero for a liquid whose density does not change with temperature.</p>
</html>"));
end s_T;
