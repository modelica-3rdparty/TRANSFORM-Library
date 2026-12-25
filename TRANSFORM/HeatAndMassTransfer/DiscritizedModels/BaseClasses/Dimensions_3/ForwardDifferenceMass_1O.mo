within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model ForwardDifferenceMass_1O "Diffusion by first-order difference between nodes"
  extends Dimensions_3.PartialDistributedMassFlow;
equation
  if adiabaticDims[1] == false then
    for ic in 1:nC loop
      for i in 1:nFM_1 loop
        for j in 1:nVs[2] loop
          for k in 1:nVs[3] loop
            n_flows_1[i, j, k, ic] = -0.5*(D_abs_1[i, j, k, ic] + D_abs_1[i + 1,
              j, k, ic])*crossAreas_1[i, j, k]*(Cs_1[i + 1, j, k, ic] - Cs_1[i,
              j, k, ic])/lengths_1[i, j, k];
          end for;
        end for;
      end for;
    end for;
  else
    for ic in 1:nC loop
      for i in 1:nFM_1 loop
        for j in 1:nVs[2] loop
          for k in 1:nVs[3] loop
            n_flows_1[i, j, k, ic] = 0;
          end for;
        end for;
      end for;
    end for;
  end if;
  if adiabaticDims[2] == false then
    for ic in 1:nC loop
      for i in 1:nVs[1] loop
        for j in 1:nFM_2 loop
          for k in 1:nVs[3] loop
            n_flows_2[i, j, k, ic] = -0.5*(D_abs_2[i, j, k, ic] + D_abs_2[i, j
               + 1, k, ic])*crossAreas_2[i, j, k]*(Cs_2[i, j + 1, k, ic] - Cs_2
              [i, j, k, ic])/lengths_2[i, j, k];
          end for;
        end for;
      end for;
    end for;
  else
    for ic in 1:nC loop
      for i in 1:nVs[1] loop
        for j in 1:nFM_2 loop
          for k in 1:nVs[3] loop
            n_flows_2[i, j, k, ic] = 0;
          end for;
        end for;
      end for;
    end for;
  end if;
  if adiabaticDims[3] == false then
    for ic in 1:nC loop
      for i in 1:nVs[1] loop
        for j in 1:nVs[2] loop
          for k in 1:nFM_3 loop
            n_flows_3[i, j, k, ic] = -0.5*(D_abs_3[i, j, k, ic] + D_abs_3[i, j,
              k + 1, ic])*crossAreas_3[i, j, k]*(Cs_3[i, j, k + 1, ic] - Cs_3[i,
              j, k, ic])/lengths_3[i, j, k];
          end for;
        end for;
      end for;
    end for;
  else
    for ic in 1:nC loop
      for i in 1:nVs[1] loop
        for j in 1:nVs[2] loop
          for k in 1:nFM_3 loop
            n_flows_3[i, j, k, ic] = 0;
          end for;
        end for;
      end for;
    end for;
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Diffusion of each trace substance between neighboring volumes along all three dimensions, from the concentration difference (Fick's law). It is the default <code>DiffusionModel</code> of <code>HMTransfer_3D</code>; <code>ParabolicFluxMass</code> is more accurate with few volumes.</p>
<h4>Equations</h4>
<p>For the step from node <code>i</code> to node <code>i + 1</code>, with the diffusion coefficient <code>D</code> [m2/s] of the substance, the area <code>A</code> of the face between them and the distance <code>l</code> between them:</p>
<pre>
n_flow = 1/2*(D[i] + D[i + 1])*A*(C[i] - C[i + 1])/l
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>In steady state it is exact for a flat wall with a constant diffusion coefficient and no source. In a cylinder or a sphere, with a source, or while the wall stores the substance, it approaches the exact result as the number of volumes grows.</li>
<li>The substances do not affect each other, and a temperature difference drives no diffusion.</li>
<li>Where <code>adiabaticDims</code> is true, the flow rates of that dimension are zero.</li>
</ul>
</html>"));
end ForwardDifferenceMass_1O;
