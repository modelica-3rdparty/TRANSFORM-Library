within TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations;
partial model PartialMethod "Base model of the relations with one formula for C_r > 0"
  extends PartialEffectivenessNTU;
  SItf.NonDim method "Effectiveness or NTU from the formula for C_r > 0";
  parameter Boolean epsilonMethod=true
    "= true to use the formula epsilon = f(NTU), false NTU = f(epsilon)"
    annotation (Dialog(tab="Advanced"));
equation
  if epsilonMethod then
    epsilon = Math.spliceTanh(
      method,
      1 - exp(-NTU),
      C_r,
      0.01);
  else
    NTU = Math.spliceTanh(
      method,
      -log(1 - epsilon),
      C_r,
      0.01);
  end if;
  annotation (
    defaultComponentName="effectivenessNTU",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the relations that have one formula for all ratios <code>C_r</code> above zero. The model of a flow arrangement gives this formula as <code>method</code>. Below a ratio of 0.01 the result goes over towards <code>epsilon = 1 - exp(-NTU)</code>, the limit of every arrangement for a fluid that boils or condenses. At a ratio of zero it is the mean of the formula and this limit.</p>
<h4>Use</h4>
<ul>
<li>Set <code>epsilonMethod = inputNTU</code>, if the arrangement has both formulas. Otherwise the tool solves the given formula for the other quantity.</li>
<li><code>method</code> must itself tend to the limit as <code>C_r</code> goes to zero, and must have that value at zero.</li>
</ul>
</html>"));
end PartialMethod;
