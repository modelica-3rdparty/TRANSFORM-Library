within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model ForwardDifference_1O "Conduction by first-order difference between nodes"
  extends TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3.PartialDistributedFlow;
equation
  if adiabaticDims[1] == false then
    for i in 1:nFM_1 loop
      for j in 1:nVs[2] loop
        for k in 1:nVs[3] loop
          Q_flows_1[i, j, k] = -0.5*(lambdas_1[i, j, k] + lambdas_1[i + 1, j, k])
            *crossAreas_1[i, j, k]*(Ts_1[i + 1, j, k] - Ts_1[i, j, k])/
            lengths_1[i, j, k];
        end for;
      end for;
    end for;
  else
    for i in 1:nFM_1 loop
      for j in 1:nVs[2] loop
        for k in 1:nVs[3] loop
          Q_flows_1[i, j, k] = 0;
        end for;
      end for;
    end for;
  end if;
  if adiabaticDims[2] == false then
    for i in 1:nVs[1] loop
      for j in 1:nFM_2 loop
        for k in 1:nVs[3] loop
          Q_flows_2[i, j, k] = -0.5*(lambdas_2[i, j, k] + lambdas_2[i, j + 1, k])
            *crossAreas_2[i, j, k]*(Ts_2[i, j + 1, k] - Ts_2[i, j, k])/
            lengths_2[i, j, k];
        end for;
      end for;
    end for;
  else
    for i in 1:nVs[1] loop
      for j in 1:nFM_2 loop
        for k in 1:nVs[3] loop
          Q_flows_2[i, j, k] = 0;
        end for;
      end for;
    end for;
  end if;
  if adiabaticDims[3] == false then
    for i in 1:nVs[1] loop
      for j in 1:nVs[2] loop
        for k in 1:nFM_3 loop
          Q_flows_3[i, j, k] = -0.5*(lambdas_3[i, j, k] + lambdas_3[i, j, k + 1])
            *crossAreas_3[i, j, k]*(Ts_3[i, j, k + 1] - Ts_3[i, j, k])/
            lengths_3[i, j, k];
        end for;
      end for;
    end for;
  else
    for i in 1:nVs[1] loop
      for j in 1:nVs[2] loop
        for k in 1:nFM_3 loop
          Q_flows_3[i, j, k] = 0;
        end for;
      end for;
    end for;
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat conduction between neighboring volumes along all three dimensions, from their temperature difference. It is the default <code>ConductionModel</code> of <code>Conduction_3D</code>; <code>ParabolicFlux</code> is more accurate with few volumes.</p>
<h4>Equations</h4>
<p>For the step from node <code>i</code> to node <code>i + 1</code>, with the area <code>A</code> of the face between them and the distance <code>l</code> between them:</p>
<pre>
Q_flow = 1/2*(lambda[i] + lambda[i + 1])*A*(T[i] - T[i + 1])/l
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>In steady state it is exact for a flat wall with constant conductivity and no heat source. In a cylinder or a sphere, with a heat source, or while the wall stores heat, it approaches the exact result as the number of volumes grows.</li>
<li>Where <code>adiabaticDims</code> is true, the flow rates of that dimension are zero.</li>
</ul>
</html>"));
end ForwardDifference_1O;
