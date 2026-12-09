within TRANSFORM.Fluid.Pipes.Examples.SideFluidPorts;
model SpeciesAndTrace_Test
  "Gas of another composition and trace content injected into volume 2 of a pipe, gas drawn off volume 4"
  extends TRANSFORM.Icons.Example;
  package Medium = Modelica.Media.IdealGases.MixtureGases.SimpleNaturalGas (
      extraPropertiesNames={"A","B"}) "Six-species gas with two trace substances";
  parameter SI.MassFlowRate m_flow_main=0.01 "Main flow in at port_a";
  parameter SI.MassFraction X_main[Medium.nX]={0.92,0.048,0.005,0.002,0.015,0.01}
    "Main flow composition";
  parameter SItf.ExtraProperty C_main[Medium.nC]={1e-3,5e-3} "Main flow trace substances";
  parameter SI.MassFlowRate m_flow_inject=0.005 "Injected flow after the ramp";
  parameter SI.MassFraction X_inject[Medium.nX]={0.5,0.2,0.1,0.05,0.1,0.05}
    "Injected gas composition";
  parameter SItf.ExtraProperty C_inject[Medium.nC]={4e-3,0} "Injected trace substances";
  parameter SI.Temperature T=300 "Temperature of both flows";
  parameter SI.AbsolutePressure p_out=2e5 "Outlet pressure";
  parameter SI.AbsolutePressure p_drawOff=1.9e5 "Pressure behind the draw-off resistance";
  parameter SItf.HydraulicResistance R_drawOff=3e6 "Draw-off resistance";
  final parameter SI.MassFraction X_mix[Medium.nX]=(m_flow_main*X_main + m_flow_inject*X_inject)
      /(m_flow_main + m_flow_inject) "Flow-weighted mix of main and injected gas";
  final parameter SItf.ExtraProperty C_mix[Medium.nC]=(m_flow_main*C_main + m_flow_inject*
      C_inject)/(m_flow_main + m_flow_inject) "Flow-weighted mix of the trace substances";
  SI.Mass m=pipe.nParallel*sum(pipe.ms) "Gas in the pipe";
  parameter SI.Mass m_0(fixed=false) "Gas in the pipe at the start";
  SI.Mass m_net(min=-Modelica.Constants.inf, start=0, fixed=true)
    "Integral of the mass flows into the pipe's ports";
  SI.Mass mXi[Medium.nXi]={pipe.nParallel*sum(pipe.mXis[:, k]) for k in 1:Medium.nXi}
    "Mass of each species in the pipe";
  parameter SI.Mass mXi_0[Medium.nXi](each fixed=false) "Mass of each species at the start";
  SI.Mass mXi_net[Medium.nXi](each min=-Modelica.Constants.inf, each start=0, each fixed=true)
    "Integral of the species mass flows into the pipe's ports";
  SItf.ExtraPropertyExtrinsic mC[Medium.nC]={pipe.nParallel*sum(pipe.mCs[:, k]) for k in 1:
      Medium.nC} "Amount of each trace substance in the pipe";
  parameter SItf.ExtraPropertyExtrinsic mC_0[Medium.nC](each fixed=false)
    "Amount of each trace substance at the start";
  SItf.ExtraPropertyExtrinsic mC_net[Medium.nC](each start=0, each fixed=true)
    "Integral of the trace substance flows into the pipe's ports";
  SI.Energy U=pipe.nParallel*sum(pipe.Us) "Internal energy of the gas in the pipe";
  parameter SI.Energy U_0(fixed=false) "Internal energy at the start";
  SI.Energy E_net(start=0, fixed=true)
    "Integral of the enthalpy flows into the pipe's ports and of the work term";
  SItf.NonDim massError=(m_net - (m - m_0))/max(abs(m - m_0), 1e-9)
    "Mass in minus out minus stored, over stored";
  SItf.NonDim speciesErrors[Medium.nXi]={(mXi_net[k] - (mXi[k] - mXi_0[k]))/max(abs(mXi[k] -
      mXi_0[k]), 1e-9) for k in 1:Medium.nXi}
    "Species mass in minus out minus stored, over stored";
  SItf.NonDim traceErrors[Medium.nC]={(mC_net[k] - (mC[k] - mC_0[k]))/max(abs(mC[k] - mC_0[k]),
      1e-12) for k in 1:Medium.nC}
    "Trace substance in minus out minus stored, over stored";
  SItf.NonDim energyError=(E_net - (U - U_0))/max(abs(U - U_0), 1)
    "Energy in minus out minus stored, over stored";
  TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface pipe(
    redeclare package Medium = Medium,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        dimension=0.05,
        length=5,
        nV=5),
    iVs={2,4},
    p_a_start=p_out + 1e3,
    p_b_start=p_out,
    T_a_start=T,
    X_a_start=X_main,
    C_a_start=C_main,
    m_flow_a_start=m_flow_main,
    energyDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial,
    massDynamics=Modelica.Fluid.Types.Dynamics.FixedInitial)
    "Horizontal pipe with a side port on volume 2 and one on volume 4"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T main(
    redeclare package Medium = Medium,
    m_flow=m_flow_main,
    T=T,
    X=X_main,
    C=C_main,
    nPorts=1) "Main flow in"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Modelica.Blocks.Sources.Ramp m_flow_injectRamp(
    height=m_flow_inject,
    duration=2,
    startTime=2) "Injected flow"
    annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T inject(
    redeclare package Medium = Medium,
    use_m_flow_in=true,
    T=T,
    X=X_inject,
    C=C_inject,
    nPorts=1) "Gas of another composition into volume 2"
    annotation (Placement(transformation(extent={{-60,50},{-40,70}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance drawOffResistance(
    redeclare package Medium = Medium,
    R=R_drawOff) "Resistance between volume 4 and the draw-off"
    annotation (Placement(transformation(extent={{30,50},{50,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT drawOff(
    redeclare package Medium = Medium,
    p=p_drawOff,
    T=T,
    X=X_main,
    C=C_main,
    nPorts=1) "Gas drawn off volume 4"
    annotation (Placement(transformation(extent={{90,50},{70,70}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT outlet(
    redeclare package Medium = Medium,
    p=p_out,
    T=T,
    X=X_main,
    C=C_main,
    nPorts=1) "Pipe outlet"
    annotation (Placement(transformation(extent={{80,-10},{60,10}})));
  inner TRANSFORM.Fluid.SystemTF systemTF
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=2*Medium.nXi + 2*Medium.nC + 2,
    x=cat(1, pipe.mediums[5].Xi, pipe.Cs[5, :], speciesErrors, traceErrors, {massError,energyError}),
    x_reference=cat(1, X_mix[1:Medium.nXi], C_mix, zeros(Medium.nXi), zeros(Medium.nC), {0,0}))
    annotation (Placement(transformation(extent={{-100,80},{-80,100}})));
initial equation
  m_0 = m;
  mXi_0 = mXi;
  mC_0 = mC;
  U_0 = U;
equation
  der(m_net) = pipe.port_a.m_flow + pipe.port_b.m_flow + sum(pipe.fluidPorts.m_flow);
  der(mXi_net) = pipe.port_a.m_flow*actualStream(pipe.port_a.Xi_outflow) + pipe.port_b.m_flow*
    actualStream(pipe.port_b.Xi_outflow) + {sum(pipe.fluidPorts[i].m_flow*actualStream(pipe.fluidPorts[i].Xi_outflow[k])
    for i in 1:pipe.nFluidPorts) for k in 1:Medium.nXi};
  der(mC_net) = pipe.port_a.m_flow*actualStream(pipe.port_a.C_outflow) + pipe.port_b.m_flow*
    actualStream(pipe.port_b.C_outflow) + {sum(pipe.fluidPorts[i].m_flow*actualStream(pipe.fluidPorts[i].C_outflow[k])
    for i in 1:pipe.nFluidPorts) for k in 1:Medium.nC};
  der(E_net) = pipe.port_a.m_flow*actualStream(pipe.port_a.h_outflow) + pipe.port_b.m_flow*
    actualStream(pipe.port_b.h_outflow) + sum(pipe.fluidPorts[i].m_flow*actualStream(pipe.fluidPorts[i].h_outflow)
    for i in 1:pipe.nFluidPorts) + pipe.nParallel*sum(pipe.Wb_flows);
  connect(main.ports[1], pipe.port_a)
    annotation (Line(points={{-60,0},{-20,0}}, color={0,127,255}));
  connect(pipe.port_b, outlet.ports[1])
    annotation (Line(points={{20,0},{60,0}}, color={0,127,255}));
  connect(m_flow_injectRamp.y, inject.m_flow_in)
    annotation (Line(points={{-79,60},{-70,60},{-70,68},{-60,68}}, color={0,0,127}));
  connect(inject.ports[1], pipe.fluidPorts[1])
    annotation (Line(points={{-40,60},{8,60},{8,10}}, color={0,127,255}));
  connect(pipe.fluidPorts[2], drawOffResistance.port_a)
    annotation (Line(points={{8,10},{8,40},{20,40},{20,60},{33,60}}, color={0,127,255}));
  connect(drawOffResistance.port_b, drawOff.ports[1])
    annotation (Line(points={{47,60},{70,60}}, color={0,127,255}));
  annotation (experiment(StopTime=30, Tolerance=1e-08), Documentation(info="<html>
<p>A horizontal pipe of five volumes carries 0.01 kg/s of a six-species gas with two trace substances. From 2 s to 4 s an injection into volume 2 (<code>pipe.fluidPorts[1]</code>) ramps up to 0.005 kg/s of gas of another composition and trace content, and volume 4 (<code>pipe.fluidPorts[2]</code>) is drawn off through a linear resistance to a lower pressure.</p>
<h4>What to look at</h4>
<p>At steady state the composition and trace substances of volume 5 (the outlet) are the flow-weighted mix of the main and injected flows, <code>X_mix</code> and <code>C_mix</code>, computed from the parameters. <code>speciesErrors</code>, <code>traceErrors</code>, <code>massError</code> and <code>energyError</code> compare what entered through all ports with what the pipe stored, for each species and trace substance, the total mass and the energy.</p>
<h4>Expected results</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Variable</th><th>Reference</th></tr>
<tr><td>Outlet volume mass fractions</td><td><code>pipe.mediums[5].Xi</code></td><td><code>X_mix[1:Medium.nXi]</code></td></tr>
<tr><td>Outlet volume trace substances</td><td><code>pipe.Cs[5, :]</code></td><td><code>C_mix</code></td></tr>
<tr><td>Species balance errors over the stored change</td><td><code>speciesErrors</code></td><td>0</td></tr>
<tr><td>Trace substance balance errors over the stored change</td><td><code>traceErrors</code></td><td>0</td></tr>
<tr><td>Mass balance error over the stored change</td><td><code>massError</code></td><td>0</td></tr>
<tr><td>Energy balance error over the stored change</td><td><code>energyError</code></td><td>0</td></tr>
</table>
</html>"));
end SpeciesAndTrace_Test;
