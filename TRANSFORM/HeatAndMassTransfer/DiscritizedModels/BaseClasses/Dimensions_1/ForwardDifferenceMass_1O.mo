within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model ForwardDifferenceMass_1O "Diffusion by first-order difference between nodes"
  extends PartialDistributedMassFlow;
equation
  for ic in 1:nC loop
  for i in 1:nFM_1 loop
    n_flows_1[i,ic] = -0.5*(D_abs_1[i,ic] + D_abs_1[i + 1,ic])*crossAreas_1[i]*(Cs_1[i + 1,ic]
       -Cs_1 [i,ic])/lengths_1[i];
  end for;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Diffusion of each trace substance between neighboring volumes along dimension 1, from the concentration difference (Fick's law). It is the default <code>DiffusionModel</code> of <code>HMTransfer_1D</code>; <code>ParabolicFluxMass</code> is more accurate with few volumes.</p>
<h4>Equations</h4>
<p>For the step from node <code>i</code> to node <code>i + 1</code>, with the diffusion coefficient <code>D</code> [m2/s] of the substance, the area <code>A</code> of the face between them and the distance <code>l</code> between them:</p>
<pre>
n_flow = 1/2*(D[i] + D[i + 1])*A*(C[i] - C[i + 1])/l
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>In steady state it is exact for a flat wall with a constant diffusion coefficient and no source. In a cylinder or a sphere, with a source, or while the wall stores the substance, it approaches the exact result as the number of volumes grows.</li>
<li>The substances do not affect each other, and a temperature difference drives no diffusion.</li>
</ul>
</html>"));
end ForwardDifferenceMass_1O;
