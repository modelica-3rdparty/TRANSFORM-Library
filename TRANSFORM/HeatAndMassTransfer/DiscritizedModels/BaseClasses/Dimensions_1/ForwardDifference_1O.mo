within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model ForwardDifference_1O "Conduction by first-order difference between nodes"
  extends TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.PartialDistributedFlow;
equation
  for i in 1:nFM_1 loop
    Q_flows_1[i] = -0.5*(lambdas_1[i] + lambdas_1[i + 1])*crossAreas_1[i]*(Ts_1[i + 1]
       - Ts_1[i])/lengths_1[i];
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat conduction between neighboring volumes along dimension 1, from their temperature difference. It is the default <code>ConductionModel</code> of <code>Conduction_1D</code>; <code>ParabolicFlux</code> is more accurate with few volumes.</p>
<h4>Equations</h4>
<p>For the step from node <code>i</code> to node <code>i + 1</code>, with the area <code>A</code> of the face between them and the distance <code>l</code> between them:</p>
<pre>
Q_flow = 1/2*(lambda[i] + lambda[i + 1])*A*(T[i] - T[i + 1])/l
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>In steady state it is exact for a flat wall with constant conductivity and no heat source. In a cylinder or a sphere, with a heat source, or while the wall stores heat, it approaches the exact result as the number of volumes grows.</li>
</ul>
</html>"));
end ForwardDifference_1O;
