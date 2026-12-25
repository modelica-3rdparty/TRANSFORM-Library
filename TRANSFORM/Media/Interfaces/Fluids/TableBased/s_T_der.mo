within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function s_T_der "Time derivative of the specific entropy from temperature"
  import Modelica.Units.Conversions.to_degC;
  extends Modelica.Icons.Function;
  input Temperature T "Temperature";
  input Real dT "Temperature derivative";
  output Real ds "Derivative of specific entropy at T";
algorithm
  ds := Polynomials.evaluate(poly_Cp, if TinK then T else to_degC(T))/T*dT;
 annotation(smoothOrder=1,
    Documentation(info="<html>
<p>Time derivative of <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased.s_T\">s_T</a>: the heat capacity at <code>T</code> divided by <code>T</code>, times <code>dT</code>, the time derivative of the temperature. A tool uses it when it differentiates the entropy; a model does not call it.</p>
</html>"));
end s_T_der;
