within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model BackwardDifferenceMass_1O "Diffusion by first-order difference between nodes"
  extends PartialDistributedMassFlow;
equation
  for ic in 1:nC loop
  for i in 2:nFM_1 + 1 loop
    n_flows_1[i - 1,ic] = -0.5*(D_abs_1[i,ic] + D_abs_1[i - 1,ic])*crossAreas_1[i - 1]*(Cs_1
          [i,ic] -Cs_1 [i - 1,ic])/lengths_1[i - 1];
  end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Diffusion of each trace substance between neighboring volumes along dimension 1, from the concentration difference (Fick's law). It is written for the step that ends at a node, and gives the same result as <code>ForwardDifferenceMass_1O</code>, whose page has the limits.</p>
<h4>Equations</h4>
<p>For the step from node <code>i - 1</code> to node <code>i</code>, with the diffusion coefficient <code>D</code> [m2/s] of the substance, the area <code>A</code> of the face between them and the distance <code>l</code> between them:</p>
<pre>
n_flow = -1/2*(D[i] + D[i - 1])*A*(C[i] - C[i - 1])/l
</pre>
</html>"));
end BackwardDifferenceMass_1O;
