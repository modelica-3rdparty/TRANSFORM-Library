model HeatedRodNodes "Heated rod calculated at nodes, cooled at its surface"
  import TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod;
  parameter Integer nR=5 "Nodes along the radius";
  parameter Integer nZ=6 "Nodes along the length";
  ClassicalMethod.Cylinder_FD rod(
    redeclare package Material = TRANSFORM.Media.Solids.CustomSolids.Lambda_20_d_8000_cp_500,
    nR=nR, nZ=nZ, r_outer=0.01, length=1,
    use_q_ppp=true,
    Ts_start=fill(300, nR, nZ));
  Modelica.Blocks.Sources.RealExpression power[nR,nZ](each y=5e7) "W/m3";
  ClassicalMethod.BoundaryConditions.Adiabatic_FD axis(nNodes=nZ), low(nNodes=nR), high(nNodes=nR);
  ClassicalMethod.BoundaryConditions.Convection_FD film(
    nNodes=nZ, alphas=fill(5000, nZ), Areas=rod.solutionMethod.A_outer);
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.Temperature water[nZ](each T=300);
equation
  connect(power.y, rod.q_ppp_input);
  connect(axis.port, rod.heatPorts_inner);
  connect(low.port, rod.heatPorts_bottom);
  connect(high.port, rod.heatPorts_top);
  connect(rod.heatPorts_outer, film.port_a);
  connect(film.port_b, water.port);
  annotation (experiment(StopTime=100));
end HeatedRodNodes;
