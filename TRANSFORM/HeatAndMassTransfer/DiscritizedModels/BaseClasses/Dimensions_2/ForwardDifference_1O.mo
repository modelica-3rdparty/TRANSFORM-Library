within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2;
model ForwardDifference_1O "Conduction by first-order difference between nodes"
  extends TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2.PartialDistributedFlow;
equation
  if adiabaticDims[1] == false then
    for i in 1:nFM_1 loop
      for j in 1:nVs[2] loop
        Q_flows_1[i, j] = -0.5*(lambdas_1[i, j] + lambdas_1[i + 1, j])*
          crossAreas_1[i, j]*(Ts_1[i + 1, j] - Ts_1[i, j])/lengths_1[i, j];
      end for;
    end for;
  else
    for i in 1:nFM_1 loop
      for j in 1:nVs[2] loop
        Q_flows_1[i, j] = 0;
      end for;
    end for;
  end if;
  if adiabaticDims[2] == false then
    for i in 1:nVs[1] loop
      for j in 1:nFM_2 loop
        Q_flows_2[i, j] = -0.5*(lambdas_2[i, j] + lambdas_2[i, j + 1])*
          crossAreas_2[i, j]*(Ts_2[i, j + 1] - Ts_2[i, j])/lengths_2[i, j];
      end for;
    end for;
  else
    for i in 1:nVs[1] loop
      for j in 1:nFM_2 loop
        Q_flows_2[i, j] = 0;
      end for;
    end for;
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat conduction between neighboring volumes along both dimensions, from their temperature difference. It is the default <code>ConductionModel</code> of <code>Conduction_2D</code>; <code>ParabolicFlux</code> is more accurate with few volumes.</p>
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
