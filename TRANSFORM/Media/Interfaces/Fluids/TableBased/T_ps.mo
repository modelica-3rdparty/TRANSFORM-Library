within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function T_ps "Compute temperature from pressure and specific entropy"
  extends Modelica.Icons.Function;
  input AbsolutePressure p "Pressure (unused)";
  input SpecificEntropy s "Specific entropy";
  output Temperature T "Temperature";

protected
  function f_nonlinear "Solve s_T(T) for T with given s"
    extends Modelica.Math.Nonlinear.Interfaces.partialScalarFunction;
    input SpecificEntropy s "Specific entropy";
  algorithm
    y := s_T(T=u) - s;
  end f_nonlinear;

algorithm
  T := Modelica.Math.Nonlinear.solveOneNonlinearEquation(
    function f_nonlinear(s=s), T_min, T_max);
  annotation (Documentation(info="<html>
<p>Temperature at which <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased.s_T\">s_T</a> gives the specific entropy <code>s</code>. It is found by iteration between <code>T_min</code> and <code>T_max</code> of the medium, so the entropy must lie between its values at these two temperatures. The pressure has no effect.</p>
</html>"));
end T_ps;
