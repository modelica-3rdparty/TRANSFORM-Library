within TRANSFORM.Fluid.Machines;
model MultiStageTurbine
  "Multistage steam turbine model with extraction taps"
  import Modelica.Fluid.Types.Dynamics;
  import SI = Modelica.Units.SI;
  replaceable package Medium = Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialMedium
    annotation (__Dymola_choicesAllMatching=true);

  parameter Integer nStages(min=1) = 3 "# of expansion stages";
  parameter Real eta_is = 0.85 "Isentropic efficiency of every stage";

  parameter SI.Pressure p_nominal[nStages + 1]
    "Nominal pressures: inlet, each extraction tap, outlet";
  parameter SI.MassFlowRate m_flow_nominal[nStages]
    "Nominal flow through each stage, net of extractions";

  parameter SI.Temperature T_in_nominal = 520 "Nominal inlet temperature of stage 1";
  parameter SI.Volume V_tap = 20
    "Volume at each extraction tap";
  parameter Boolean use_vapourBackflow_b = false
    "= true to return saturated vapor on reverse flow at port_b"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Exhaust"));
  parameter SI.Temperature dT_superheat_nominal = 5
    "Superheat in the default T_nominal after stage 1"
    annotation (Dialog(tab="Advanced", group="Stodola sizing"));

  // Per-stage nominal inlet T — the temperature at which each stage's Stodola Kt
  // is evaluated. Overridable: the DEFAULT assumes the expansion stays near
  // saturation (inlet T for stage 1, Tsat(p)+dT_superheat_nominal for the rest),
  // which is right for saturated-steam cycles and WRONG for a high-superheat one.
  //
  // Kt ~ m_flow_nominal / sqrt(p*rho(p,T_nominal)), so it goes as 1/sqrt(rho): a
  // stage sized on the wrong density passes sqrt(rho_actual/rho_nominal) of its
  // design flow, backs up, and walks the whole downstream pressure ladder.
  // MEASURED on the 3-stage unit test: with a 773 K / 6 MPa inlet (~224 K
  // superheat) the default puts stage 2's nominal at 490.5 K while it actually
  // sees 642 K — rho 8.08 vs 9.87 kg/m3, 18 % low — and tap 1 lands +15.2 % off
  // the design ladder. Near saturation (570 K, ~21 K superheat) the same test
  // holds the ladder to -3.6 %.
  //
  // SET THIS EXPLICITLY for a superheated expansion: one entry per stage, each
  // the temperature that stage's inlet will actually sit at. Two passes is the
  // practical route — run with the default, read the settled stage inlet
  // temperatures, feed them back.
  parameter SI.Temperature T_nominal[nStages] = cat(
    1,
    {T_in_nominal},
    {Medium.saturationTemperature(p_nominal[i]) + dT_superheat_nominal
     for i in 2:nStages})
    "Nominal inlet temperature of each stage"
    annotation (Dialog(tab="Advanced", group="Stodola sizing"));

  // Initialization (boundary pressures + enthalpies).
  parameter SI.Pressure p_start[nStages + 1] = p_nominal "Start pressures: inlet, each extraction tap, outlet";
  final parameter SI.SpecificEnthalpy h_start[nStages + 1] = cat(
    1,
    {Medium.specificEnthalpy_pT(p_start[1], T_in_nominal)},
    {Medium.dewEnthalpy(Medium.setSat_p(p_start[i])) - 30e3 for i in 2:nStages},
    {Medium.dewEnthalpy(Medium.setSat_p(p_start[nStages + 1])) - 50e3}) "Start specific enthalpies: inlet, each extraction tap, outlet";

  // Ports
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium)
    "Steam inlet"
    annotation (Placement(transformation(extent={{-110,50},{-90,70}}),
      iconTransformation(extent={{-110,50},{-90,70}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium)
    "Steam exhaust"
    annotation (Placement(transformation(extent={{90,50},{110,70}}),
      iconTransformation(extent={{90,50},{110,70}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_State drain_extract[nStages - 1](
    redeclare each package Medium = Medium)
    "Extraction taps, one between each pair of stages"
    annotation (Placement(transformation(extent={{-10,-110},{10,-90}}),
      iconTransformation(extent={{-10,-110},{10,-90}})));
  Modelica.Mechanics.Rotational.Interfaces.Flange_a shaft_a "Shaft at the inlet end"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}}),
      iconTransformation(extent={{-110,-10},{-90,10}})));
  Modelica.Mechanics.Rotational.Interfaces.Flange_b shaft_b "Shaft at the exhaust end"
    annotation (Placement(transformation(extent={{90,-10},{110,10}}),
      iconTransformation(extent={{90,-10},{110,10}})));

  // Internals
  TRANSFORM.Fluid.Machines.SteamTurbine stages[nStages](
    redeclare each package Medium = Medium,
    m_flow_nominal=m_flow_nominal,
    p_inlet_nominal=p_nominal[1:nStages],
    p_outlet_nominal=p_nominal[2:nStages + 1],
    T_nominal=T_nominal,
    p_a_start=p_start[1:nStages],
    p_b_start=p_start[2:nStages + 1],
    each use_T_start=false,
    h_a_start=h_start[1:nStages],
    h_b_start=h_start[2:nStages + 1],
    redeclare each model Eta_wetSteam =
      TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency.eta_Constant (
        eta_nominal=eta_is)) "Expansion stages"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

  TRANSFORM.Fluid.Volumes.MixingVolume vols[nStages - 1](
    redeclare each package Medium = Medium,
    each nPorts_a=1,
    each nPorts_b=2,
    p_start=p_start[2:nStages],
    each use_T_start=false,
    h_start=h_start[2:nStages],
    each energyDynamics=Dynamics.FixedInitial,
    redeclare each model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (
        V=V_tap)) "Extraction tap volumes"
    annotation (Placement(transformation(extent={{-10,10},{10,30}})));

  TRANSFORM.Fluid.Machines.ReverseVapourEnthalpy exhaustBackflow(
    redeclare package Medium = Medium) if use_vapourBackflow_b
    "Saturated vapor on reverse flow into the last stage"
    annotation (Placement(transformation(extent={{50,50},{70,70}})));

equation
  connect(port_a, stages[1].portHP)
    annotation (Line(points={{-100,60},{-80,60},{-80,6},{-10,6}},
                                                  color={0,127,255}));
  connect(shaft_a, stages[1].shaft_a)
    annotation (Line(points={{-100,0},{-10,0}},                   color={0,0,0}));
  for i in 1:nStages - 1 loop
    connect(stages[i].portLP, vols[i].port_a[1]);
    connect(vols[i].port_b[1], stages[i + 1].portHP);
    connect(vols[i].port_b[2], drain_extract[i]);
    connect(stages[i].shaft_b, stages[i + 1].shaft_a);
  end for;
  if use_vapourBackflow_b then
    connect(stages[nStages].portLP, exhaustBackflow.port_a)
      annotation (Line(points={{10,6},{40,6},{40,60},{50,60}}, color={0,127,255}));
    connect(exhaustBackflow.port_b, port_b)
      annotation (Line(points={{70,60},{100,60}}, color={0,127,255}));
  else
    connect(stages[nStages].portLP, port_b)
      annotation (Line(points={{10,6},{80,6},{80,60},{100,60}},
                                                   color={0,127,255}));
  end if;
  connect(stages[nStages].shaft_b, shaft_b)
    annotation (Line(points={{10,0},{100,0}},          color={0,0,0}));

  annotation (
    Icon(coordinateSystem(extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{58,66},{92,54}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,127,255}),
        Rectangle(
          extent={{-94,66},{-74,54}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,127,255}),
        Rectangle(
          extent={{-6,23},{6,-23}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillPattern=FillPattern.VerticalCylinder,
          fillColor={0,127,255},
          origin={-68,43},
          rotation=180),
        Rectangle(
          extent={{-96,6},{104,-6}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={160,160,164}),
      Text(extent={{-100,120},{100,100}},textString="%name", textColor={0,0,0}),
        Polygon(
          points={{-80,26},{-80,-34},{80,-76},{80,76},{-80,26}},
          lineColor={0,0,0},
          fillColor={0,114,208},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-24,38},{24,52},{24,-54},{-24,-42},{-24,38}},
          fillPattern=FillPattern.Solid,
          fillColor={43,156,208},
          pattern=LinePattern.None),
        Polygon(
          points={{28,54},{76,70},{76,-66},{28,-54},{28,54}},
          fillPattern=FillPattern.Solid,
          fillColor={129,183,208},
          pattern=LinePattern.None),
        Polygon(
          points={{-76,22},{-28,36},{-28,-42},{-76,-30},{-76,22}},
          fillPattern=FillPattern.Solid,
          fillColor={0,56,102},
          pattern=LinePattern.None),
        Line(points={{-100,60},{-62,60}}, pattern=LinePattern.None),
        Line(points={{-100,60},{-60,58},{-64,44}}, pattern=LinePattern.None),
        Line(points={{-32,72},{-72,92}}, pattern=LinePattern.None)}),
    Documentation(info="<html>
<p>A steam turbine built from <code>nStages</code> <code>SteamTurbine</code> models in series on one shaft, with a volume and an extraction port between each pair. Each stage follows Stodola's law, sized at its own nominal point, so the nominal data must be right for every stage.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The efficiency <code>eta_is</code> has no correction for wet steam.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Give each stage its own flow in <code>m_flow_nominal</code>: the inlet flow less all extractions before it. With the inlet flow for every stage, the tap pressures settle too low.</li>
<li>Set <code>T_nominal</code> when the steam stays well superheated: the default assumes an expansion close to saturation. Read the stage inlet temperatures from a first run.</li>
<li>Every entry of <code>T_nominal</code> must be on the vapor side. One below saturation sizes the stage at liquid density and almost closes it.</li>
<li>Set <code>use_vapourBackflow_b = true</code> when the exhaust volume can push flow back into the turbine (see <code>ReverseVapourEnthalpy</code>).</li>
</ul>
</html>"));
end MultiStageTurbine;
