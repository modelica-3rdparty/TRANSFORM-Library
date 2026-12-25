within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function density_T "Return density as function of temperature"
  extends Modelica.Icons.Function;

  input Temperature T "Temperature";
  output Density d "Density";
algorithm
  d := Polynomials.evaluate(poly_rho, if TinK then T else
    Modelica.Units.Conversions.to_degC(T));
  annotation(Inline=true,smoothOrder=2,
    Documentation(info="<html>
<p>Density as a polynomial in temperature. <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased\">TableBased</a> fits the coefficients <code>poly_rho</code>, of degree <code>npolDensity</code>, to <code>tableDensity</code> of the medium. <code>TinK</code> tells whether the tables, and so the polynomials, are in K or in degrees Celsius; <code>T</code> here is always in K.</p>
<p>The result is not limited to the range of the table.</p>
</html>"));
end density_T;
