within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function h_T_der "Compute specific enthalpy from temperature"
  import Modelica.Units.Conversions.to_degC;
  extends Modelica.Icons.Function;
  input SI.Temperature T "Temperature";
  input Real dT "Temperature derivative";
  output Real dh "Derivative of Specific enthalpy at T";
algorithm
  dh := Polynomials.evaluate(poly_Cp, if TinK then T else to_degC(T))*dT;
 annotation(smoothOrder=1,
    Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased.h_T\">h_T</a>: the heat capacity at <code>T</code> times <code>dT</code>, the time derivative of the temperature. A tool uses it when it differentiates the enthalpy; a model does not call it.</p>
</html>"));
end h_T_der;
