within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model BackwardDifference_1O "Conduction by first-order difference, same as ForwardDifference_1O"
  extends TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.PartialDistributedFlow;
equation
  for i in 2:nFM_1 + 1 loop
    Q_flows_1[i - 1] = -0.5*(lambdas_1[i] + lambdas_1[i - 1])*crossAreas_1[i - 1]*(
      Ts_1[i] - Ts_1[i - 1])/lengths_1[i - 1];
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat conduction between neighboring volumes along dimension 1, from their temperature difference. It is written for the step that ends at a node, and gives the same result as <code>ForwardDifference_1O</code>, whose page has the limits.</p>
<h4>Equations</h4>
<p>For the step from node <code>i - 1</code> to node <code>i</code>, with the area <code>A</code> of the face between them and the distance <code>l</code> between them:</p>
<pre>
Q_flow = -1/2*(lambda[i] + lambda[i - 1])*A*(T[i] - T[i - 1])/l
</pre>
</html>"));
end BackwardDifference_1O;
