within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.Lumped;
partial model PartialHeatTransfer_setQ_flows "Base model of convection and radiation"
  extends PartialHeatTransfer_setT(final flagIdeal=0);
  import Modelica.Constants.sigma;
  parameter Boolean use_RadHT=false "= true to add radiation between wall and fluid"
    annotation (Evaluate=true);
  input SI.Emissivity epsilon=1 "Emissivity"
    annotation (Dialog(group="Inputs", enable=use_RadHT));
  input SI.Emissivity epsilons[nSurfaces]=fill(
      epsilon,
      nSurfaces) "Emissivity per surface, if non-uniform"
    annotation (Dialog(group="Inputs", enable=use_RadHT));
  SI.HeatFlowRate Q_flows_radHT[nSurfaces]
    "Radiation heat flow rate into the fluid";
  SI.HeatFlowRate Qs_add[nSurfaces]=zeros(nSurfaces)
    "Added heat flow rate into the fluid";
equation
  if use_RadHT then
      for i in 1:nSurfaces loop
        Q_flows_radHT[i] = sigma*epsilons[i]*surfaceAreas[i]*(Ts_wall[i] - T_fluid)
          *(Ts_wall[i]^2 + T_fluid^2)*(Ts_wall[i] + T_fluid);
      end for;
  else
    Q_flows_radHT = zeros(nSurfaces);
  end if;
    for i in 1:nSurfaces loop
      Q_flows[i] = CFs[i]*alphas[i]*surfaceAreas[i]*(Ts_wall[i]
         - T_fluid) + Qs_add[i] + Q_flows_radHT[i];
  end for;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of every heat transfer model in this package except the ideal one: it turns the heat transfer coefficient of the chosen model into the heat flow between wall and fluid, with radiation on request.</p>
<h4>Equations</h4>
<pre>Q_flows = CFs*alphas*surfaceAreas*(Ts_wall - T_fluid) + Q_flows_radHT + Qs_add
Q_flows_radHT = sigma*epsilons*surfaceAreas*(Ts_wall^4 - T_fluid^4)</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Radiation is exchanged with the fluid at its bulk temperature, not with another surface. <code>CF</code> does not act on it.</li>
</ul>
<h4>Use</h4>
<ul>
<li>A class that extends this one gives <code>alphas</code>, <code>Nus</code>, <code>m_flow</code>, <code>Re</code> and <code>Pr</code>. It may set <code>Qs_add</code> for heat that does not follow the temperature difference.</li>
</ul>
</html>"));
end PartialHeatTransfer_setQ_flows;
