within TRANSFORM.Fluid.ClosureRelations.VoidFraction.Functions.SlipRatio;
function S_simpleVelocity "Simple velocity slip ratio"
  extends Modelica.Icons.Function;
  input SI.Velocity v_p "Primary phase velocity (e.g., liquid velocity)";
  input SI.Velocity v_s "Secondary phase velocity (e.g., vapor velocity)";
  output SItf.NonDim S "Velocity slip ratio, v_s/v_p";
algorithm
  assert(v_p > 0.0, "Primary phase velocity must be greater than 0");
  S :=v_s/v_p;
  annotation (Documentation(info="<html>
<p>Slip ratio <code>S = v_s/v_p</code> from two known velocities, those of the phases themselves and not the superficial ones. The void fraction models of this package take it as <code>S</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The primary phase must move forward: a run stops where <code>v_p</code> is zero or negative.</li>
</ul>
</html>"));
end S_simpleVelocity;
