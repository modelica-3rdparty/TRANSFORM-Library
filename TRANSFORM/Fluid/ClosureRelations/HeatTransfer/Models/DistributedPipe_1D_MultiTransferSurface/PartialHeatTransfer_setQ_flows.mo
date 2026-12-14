within TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface;
partial model PartialHeatTransfer_setQ_flows "Base model of convection, added resistance and radiation"
  extends PartialHeatTransfer_setT(final flagIdeal=0);
  import Modelica.Constants.sigma;
  parameter Boolean use_RadHT=false "= true to add radiation between wall and fluid"
    annotation (Evaluate=true,Dialog(tab="Advanced",group="Inputs"));
  input SI.Emissivity epsilon=1 "Emissivity"
    annotation (Dialog(tab="Advanced",group="Inputs", enable=use_RadHT));
  input SI.Emissivity epsilons[nHT,nSurfaces]=fill(
      epsilon,
      nHT,
      nSurfaces) "Emissivity per segment and surface, if non-uniform"
    annotation (Dialog(tab="Advanced",group="Inputs", enable=use_RadHT));
  input SI.ThermalResistance R_add = 0 "Added resistance of each segment, in series with convection" annotation (Dialog(tab="Advanced",group="Inputs"));
  input SI.ThermalResistance Rs_add[nHT,nSurfaces] = fill(
      R_add,
      nHT,
      nSurfaces) "Added resistance per segment and surface, if non-uniform" annotation (Dialog(tab="Advanced",group="Inputs"));
  //SI.ThermalResistance R[nHT,nSurfaces] "Radiative heat resistance";
  SI.HeatFlowRate Q_flows_radHT[nHT,nSurfaces]
    "Radiation heat flow rate into the fluid";
  SI.HeatFlowRate Qs_add[nHT,nSurfaces]=zeros(nHT, nSurfaces)
    "Added heat flow rate into the fluid";
  SI.ThermalConductance UA[nHT,nSurfaces] "Conductance of convection and added resistance";
equation
  //R = 1/(surfaceArea*sigma*epsilon*(port_a.T^2+port_b.T^2)*(port_a.T + port_b.T));
  //port_a.Q_flow = (port_a.T - port_b.T)/R;
  if use_RadHT then
    for i in 1:nHT loop
      for j in 1:nSurfaces loop
        Q_flows_radHT[i, j] = sigma*epsilons[i, j]*surfaceAreas[i, j]*(Ts_wall[i, j] - Ts_fluid[i])*(Ts_wall[i, j]^2 + Ts_fluid[i]^2)*(Ts_wall[i, j]+ Ts_fluid[i]);
      end for;
    end for;
  else
    Q_flows_radHT = zeros(nHT, nSurfaces);
  end if;
  for i in 1:nHT loop
    for j in 1:nSurfaces loop
      //Below is rearranged to avoid division by zero
      // if use_fins then:
      // else
      //   UA[i,j] = 1/(Rs_add[i,j] + 1/(alphas[i, j]*surfaceAreas[i, j]));
      // end if;
      UA[i,j] = 1/(Rs_add[i,j] + 1/(alphas[i, j]*surfaceAreas[i, j]));
      //UA[i,j] = (alphas[i, j]*surfaceAreas[i, j])/(1 + alphas[i, j]*surfaceAreas[i, j]*Rs_add[i,j]);
      Q_flows[i, j] = CFs[i, j]*UA[i, j]*(Ts_wall[i, j]
         - Ts_fluid[i]) + Qs_add[i, j] + Q_flows_radHT[i, j];
    end for;
  end for;
  annotation (defaultComponentName="heatTransfer",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of every model in this package except <code>Ideal</code>. It turns the heat transfer coefficient of the chosen model into the heat flow between wall and fluid.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Reynolds number, Prandtl number and fluid properties are those of the bulk fluid. A correlation that needs a property at the wall temperature takes it from <code>states_wall</code>.</li>
<li><code>R_add</code> belongs to one segment and one surface: divide a resistance per area, such as a fouling factor, by <code>surfaceAreas</code> of that segment, not by the area of the whole pipe.</li>
<li>Radiation is exchanged with the fluid at its bulk temperature, not with another surface. <code>CF</code> and <code>R_add</code> do not act on it.</li>
</ul>
</html>"));
end PartialHeatTransfer_setQ_flows;
