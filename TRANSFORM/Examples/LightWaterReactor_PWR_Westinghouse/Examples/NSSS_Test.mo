within TRANSFORM.Examples.LightWaterReactor_PWR_Westinghouse.Examples;
model NSSS_Test "PWR steam supply system between fixed feedwater and steam conditions"
  import TRANSFORM;
  extends TRANSFORM.Icons.Example;
  SI.SpecificEnthalpy Ts_tube[PHS.steamGenerator.geometry.nV] = PHS.steamGenerator.tube.mediums.T;
  SI.SpecificEnthalpy hs_tube[PHS.steamGenerator.geometry.nV] = PHS.steamGenerator.tube.mediums.h;
  SI.SpecificEnthalpy hs_shell[PHS.steamGenerator.geometry.nV] = PHS.steamGenerator.shell.mediums.h;
  parameter Real rho_start(fixed=false, start=0) "Reactivity that balances the feedback of the start temperatures";
  final parameter SI.Pressure p_shell_start=PHS.data.p_shellSide + Modelica.Media.Water.StandardWater.bubbleDensity(PHS.data.sat)*Modelica.Constants.g_n*PHS.drum.level_start
    "Shell side of the steam generator, below the liquid of the drum";
  TRANSFORM.Examples.LightWaterReactor_PWR_Westinghouse.NSSS PHS(
    redeclare TRANSFORM.Examples.LightWaterReactor_PWR_Westinghouse.CS_v2 CS(PID_CR(k=0.1, Ti=20)),
    coreSubchannel(rho_input=rho_start + PHS.CR_reactivity.y),
    steamGenerator(p_a_start_shell=p_shell_start, p_b_start_shell=p_shell_start))
    annotation (Placement(transformation(extent={{-40,-42},{40,38}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={PHS.pressurizer.drum2Phase.p,
        PHS.coreSubchannel.kinetics.Q_total})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  Modelica.Fluid.Sources.Boundary_ph sink1(
    redeclare package Medium = Modelica.Media.Water.StandardWater,
    use_p_in=false,
    nPorts=1,
    p=PHS.data.p_shellSide,
    h=PHS.data.h_vsat)
    annotation (Placement(transformation(extent={{69,9},{59,19}})));
  Modelica.Fluid.Sources.Boundary_pT sink2(
    redeclare package Medium = Modelica.Media.Water.StandardWater,
    use_p_in=false,
    nPorts=1,
    T=PHS.data.T_inlet_shell,
    p=PHS.data.p_shellSide - 1e5)
    annotation (Placement(transformation(extent={{69,-23},{59,-13}})));
initial equation
  PHS.coreSubchannel.kinetics.rho = 0;
equation
  connect(PHS.port_b, sink1.ports[1])
    annotation (Line(points={{40,14},{59,14}}, color={0,127,255}));
  connect(sink2.ports[1], PHS.port_a)
    annotation (Line(points={{59,-18},{40,-18}}, color={0,127,255}));
  annotation (
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{
            100,100}})),
    experiment(
      StopTime=10000,
      __Dymola_NumberOfIntervals=1000,
      __Dymola_Algorithm="Esdirk45a"),
    __Dymola_experimentSetupOutput,
    Documentation(info="<html>
<p>The steam supply system between a source of feedwater and a steam line at fixed pressure. It starts from the nominal temperatures and pressures and finds its own steady state.</p>
<p>The initial equation finds <code>rho_start</code>, the reactivity that balances the feedback of the start temperatures, as boron would, so that the chain reaction starts steady. The controller of the rods is slower than the default of <code>CS_v2</code>: rods that answer within a second amplify the first swing of the coolant temperature to a power of several times the nominal one. In the first seconds the steam generator settles, and the power still moves by about a third.</p>
</html>"));
end NSSS_Test;
