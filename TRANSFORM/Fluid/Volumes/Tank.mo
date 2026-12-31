within TRANSFORM.Fluid.Volumes;
model Tank "Tank with a liquid level, a choice of shapes and any number of ports at given heights"
  extends TRANSFORM.Fluid.Interfaces.Records.Medium_fluid;
  import Modelica.Fluid.Types.Dynamics;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  parameter Integer nPorts=0 "# of ports" annotation (Dialog(connectorSizing=true));
  parameter SI.Height heights[nPorts]=fill(0, nPorts) "Height of each port above the bottom, in the order of the connections" annotation (Dialog(group="Ports"));
  parameter Boolean use_openings=false "= true: less liquid leaves through a port that is only partly below the level, and none through one above it" annotation (Dialog(group="Ports"), Evaluate=true);
  parameter SI.Diameter diameters[nPorts](each min=Modelica.Constants.small)=fill(0.1, nPorts) "Diameter of each port. Its lower edge is at the height of the port" annotation (Dialog(group="Ports", enable=use_openings));
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.Cylinder
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.Volume_withLevel.GenericVolume "Shape and dimensions"
    annotation (Dialog(group="Geometry"), choicesAllMatching=true);
  Geometry geometry(V_liquid=V, level(start=level_start)) "Shape and dimensions" annotation (Placement(transformation(extent={{-98,82},{-82,98}})));
  input SI.Pressure p_surface=p_start "Pressure of the gas above the liquid, not used with use_closedGas = true" annotation (Dialog(group="Inputs", enable=not use_closedGas));
  parameter Boolean use_closedGas=false "= true: the gas is closed in, so its pressure rises when the liquid takes its place" annotation (Dialog(group="Gas"), Evaluate=true);
  parameter SItf.NonDim n_gas(min=1)=1 "Exponent in p_gas*V_gas^n_gas = constant: 1 for gas that keeps its temperature, 1.4 for air in a fast change" annotation (Dialog(group="Gas", enable=use_closedGas));
  input SI.HeatFlowRate Q_gen=0 "Internal heat generation" annotation (Dialog(tab="Advanced", group="Heat Transfer"));
  input SItf.ExtraPropertyFlowRate mC_gen[Medium.nC]=fill(0, Medium.nC) "Internal trace mass generation" annotation (Dialog(tab="Advanced", group="Trace Mass Transfer"));
  input SI.Acceleration g_n=systemTF.g_n "Gravitational acceleration" annotation (Dialog(tab="Advanced", group="Inputs"));
  // Initialization
  parameter Dynamics massDynamics=Dynamics.DynamicFreeInitial "Formulation of mass, energy and species balances, not SteadyState" annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics traceDynamics=massDynamics "Formulation of trace substance balances, not SteadyState" annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  parameter SI.Height level_start "Level above the bottom" annotation (Dialog(tab="Initialization", group="Start Value: Level"));
  parameter SI.Pressure p_start=Medium.p_default "Pressure of the gas above the liquid" annotation (Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter Boolean use_T_start=true "= true to start from T_start, false from h_start" annotation (Dialog(tab="Initialization", group="Start Value: Temperature"));
  parameter SI.Temperature T_start=Medium.T_default "Temperature" annotation (Dialog(tab="Initialization", group="Start Value: Temperature", enable=use_T_start));
  parameter SI.SpecificEnthalpy h_start=Medium.specificEnthalpy_pTX(p_start, T_start, X_start) "Specific enthalpy" annotation (Dialog(tab="Initialization", group="Start Value: Specific Enthalpy", enable=not use_T_start));
  parameter SI.MassFraction X_start[Medium.nX]=Medium.X_default "Mass fraction" annotation (Dialog(tab="Initialization", group="Start Value: Species Mass Fraction", enable=Medium.nXi > 0));
  parameter SItf.ExtraProperty C_start[Medium.nC]=fill(0, Medium.nC) "Mass-specific value" annotation (Dialog(tab="Initialization", group="Start Value: Trace Substances", enable=Medium.nC > 0));
  parameter SI.PressureDifference dp_small(min=Modelica.Constants.small)=0.1 "Pressure drop below which the law of an opening is smoothed, with use_openings = true" annotation (Dialog(tab="Advanced"));
  parameter SI.MassFlowRate m_flow_small(min=0)=1e-4 "Flow out of a port above the level that does not stop the run, with use_openings = false" annotation (Dialog(tab="Advanced"));
  // Liquid. A tool that took m, U or mXi as a state would need the start volume, which the shape gives only during the run.
  SI.Height level(start=level_start, stateSelect=StateSelect.prefer) "Liquid level above the bottom";
  Medium.SpecificEnthalpy h(start=h_start_used, stateSelect=StateSelect.prefer) "Specific enthalpy";
  SI.MassFraction Xi[Medium.nXi](start=X_start[1:Medium.nXi], each stateSelect=StateSelect.prefer) "Structurally independent mass fractions";
  SItf.ExtraProperty C[Medium.nC](start=C_start, nominal={min(1, Medium.C_nominal[j]) for j in 1:Medium.nC}, each stateSelect=StateSelect.prefer) "Trace substance mass-specific value";
  Medium.ThermodynamicState state "Thermodynamic state of the liquid";
  SI.Temperature T=Medium.temperature(state) "Temperature";
  SI.Density d=Medium.density(state) "Density";
  SI.Volume V(stateSelect=StateSelect.avoid) "Volume";
  SI.Mass m(stateSelect=StateSelect.avoid) "Mass";
  SI.InternalEnergy U(stateSelect=StateSelect.avoid) "Internal energy";
  SI.Mass mXi[Medium.nXi](each stateSelect=StateSelect.avoid) "Species mass";
  // Ports
  Interfaces.FluidPort_State ports[nPorts](redeclare each package Medium = Medium, each h_outflow(start=h_start_used), each p(start=p_start)) "Fluid ports at the heights"
    annotation (Placement(transformation(extent={{-10,-110},{10,-90}}), iconTransformation(extent={{-10,-110},{10,-90}})));
  SI.DimensionlessRatio covered[nPorts] "Share of the opening of each port below the level";
  SI.PressureDifference dps_opening[nPorts] "Pressure drop of the outflow through the covered part of each port";
  SI.HeatFlowRate H_flows[nPorts] "Enthalpy flow rates into the tank";
  SI.MassFlowRate mXi_flows[nPorts, Medium.nXi] "Species mass flow rates into the tank";
  SItf.ExtraPropertyFlowRate mC_flows[nPorts, Medium.nC] "Trace substance flow rates into the tank";
  parameter Boolean use_HeatPort=false "= true to add a heat port" annotation (Dialog(tab="Advanced", group="Heat Transfer"), Evaluate=true);
  parameter Boolean use_TraceMassPort=false "= true to add a trace mass port" annotation (Dialog(tab="Advanced", group="Trace Mass Transfer"), Evaluate=true);
  parameter Real MMs[Medium.nC]=fill(1, Medium.nC) "Molar mass [kg/mol], or atoms per mole if C counts atoms" annotation (Dialog(tab="Advanced", group="Trace Mass Transfer", enable=use_TraceMassPort));
  HeatAndMassTransfer.Interfaces.HeatPort_State heatPort(T=T, Q_flow=Q_flow_internal) if use_HeatPort "Heat port at the liquid temperature"
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}}), iconTransformation(extent={{-90,-10},{-70,10}})));
  HeatAndMassTransfer.Interfaces.MolePort_State traceMassPort(nC=Medium.nC, C=C .* d ./ MMs, n_flow=mC_flow_internal ./ MMs) if use_TraceMassPort "Trace substance port at the liquid concentration"
    annotation (Placement(transformation(extent={{-90,-50},{-70,-30}}), iconTransformation(extent={{-90,-50},{-70,-30}})));
  // Outputs
  parameter Boolean use_outputs=false "= true to add the outputs level_out and T_out" annotation (Dialog(tab="Advanced", group="Outputs"), Evaluate=true);
  Modelica.Blocks.Interfaces.RealOutput level_out(final quantity="Length", final unit="m")=level if use_outputs "Liquid level above the bottom"
    annotation (Placement(transformation(extent={{80,30},{100,50}}), iconTransformation(extent={{80,30},{100,50}})));
  Modelica.Blocks.Interfaces.RealOutput T_out(final quantity="ThermodynamicTemperature", final unit="K")=T if use_outputs "Liquid temperature"
    annotation (Placement(transformation(extent={{80,-10},{100,10}}), iconTransformation(extent={{80,-10},{100,10}})));
  // Visualization
  extends TRANSFORM.Utilities.Visualizers.IconColorMap(showColors=systemTF.showColors, val_min=systemTF.val_min, val_max=systemTF.val_max, val=T);
  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));
  Real fill_icon=noEvent(max(0, min(1, geometry.level_meas_percentage/100))) "Filled share of the height, shown in the icon";
  SI.Volume V_gas=geometry.V - V "Volume of the gas";
  SI.Pressure p_gas "Pressure of the gas above the liquid";
protected
  // A start value on p_gas would, with use_closedGas = false, compete with that of the gas volume that gives p_surface.
  SI.Pressure p_closed(start=p_start) "Pressure of the closed gas, p_start with use_closedGas = false";
  final parameter SI.Volume V_gas_start(fixed=false, start=1) "Volume of the gas at the start";
  final parameter SI.SpecificEnthalpy h_start_used=if use_T_start then Medium.specificEnthalpy_pTX(p_start, T_start, X_start) else h_start "Specific enthalpy at the start";
  SI.HeatFlowRate Q_flow_internal;
  SItf.ExtraPropertyFlowRate mC_flow_internal[Medium.nC];
initial equation
  V_gas_start = max(V_gas, 1e-12*geometry.V);
  if massDynamics == Dynamics.FixedInitial then
    level = level_start;
    h = h_start_used;
    Xi = X_start[1:Medium.nXi];
  elseif massDynamics == Dynamics.SteadyStateInitial then
    der(level) = 0;
    der(h) = 0;
    der(Xi) = zeros(Medium.nXi);
  end if;
  if traceDynamics == Dynamics.FixedInitial then
    C = C_start;
  elseif traceDynamics == Dynamics.SteadyStateInitial then
    der(C) = zeros(Medium.nC);
  end if;
equation
  assert(massDynamics <> Dynamics.SteadyState and traceDynamics <> Dynamics.SteadyState, "Tank stores what flows in: SteadyState is not possible. ExpansionTank can hold its level.");
  if not use_HeatPort then
    Q_flow_internal = 0;
  end if;
  if not use_TraceMassPort then
    mC_flow_internal = zeros(Medium.nC);
  end if;
  level = geometry.level;
  // The smallest volume keeps a full tank solvable until geometry stops the run.
  p_closed = if use_closedGas then p_start*(V_gas_start/max(V_gas, 1e-12*geometry.V))^n_gas else p_start;
  p_gas = if use_closedGas then p_closed else p_surface;
  state = Medium.setState_phX(p_gas, h, Xi);
  m = V*d;
  U = m*Medium.specificInternalEnergy(state);
  mXi = m*Xi;
  der(m) = sum(ports.m_flow);
  // Work of the liquid surface, d*(h - u)*der(V): p*der(V), but with singleState u does not follow p.
  der(U) = sum(H_flows) + Q_flow_internal + Q_gen - (if Medium.singleState then d*(h - Medium.specificInternalEnergy(state)) else p_gas)*der(V);
  der(mXi) = {sum(mXi_flows[:, i]) for i in 1:Medium.nXi};
  // C is the state: see BaseClasses.PartialVolume
  m*der(C) + C*der(m) = {sum(mC_flows[:, i]) + mC_gen[i] + mC_flow_internal[i] for i in 1:Medium.nC};
  for i in 1:nPorts loop
    ports[i].p = p_gas + d*g_n*max(0, level - heights[i]) - dps_opening[i];
    ports[i].h_outflow = h;
    ports[i].Xi_outflow = Xi;
    ports[i].C_outflow = C;
    H_flows[i] = ports[i].m_flow*actualStream(ports[i].h_outflow);
    mXi_flows[i, :] = ports[i].m_flow*actualStream(ports[i].Xi_outflow);
    mC_flows[i, :] = ports[i].m_flow*actualStream(ports[i].C_outflow);
    if use_openings then
      covered[i] = TRANSFORM.Fluid.ClosureRelations.Geometry.Functions.coveredFraction_round(level - heights[i], diameters[i]);
      // The velocity in the covered part, less that in the full opening, as a loss. Solved for the flow, so that it holds for a dry opening too.
      // Liquid that flows in falls down: it has no loss, only a trace of one that keeps the equation solvable.
      // A dry opening keeps a trace of flow: without it the pressure at a dry port without flow would be undetermined.
      noEvent(if dps_opening[i] > 0 then sqrt(max(1e-6, 1 - covered[i]^2)) else 1e-3)*(-ports[i].m_flow)/(d*0.25*Modelica.Constants.pi*diameters[i]^2) = noEvent(if dps_opening[i] > 0 then max(1e-6, covered[i]) else 1)*Modelica.Fluid.Utilities.regRoot(2*dps_opening[i]/d, 2*dp_small/d);
    else
      covered[i] = noEvent(if level > heights[i] then 1 else 0);
      dps_opening[i] = 0;
      assert(noEvent(level > heights[i] or ports[i].m_flow >= -m_flow_small), "The level has fallen to a port that still takes liquid out of the tank. Stop this flow before, or set use_openings = true.");
    end if;
  end for;
  annotation (defaultComponentName="tank", Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}), graphics={
        Rectangle(
          extent={{-80,90},{80,-90}},
          lineColor={0,0,0},
          fillColor={240,240,240},
          fillPattern=FillPattern.Solid,
          radius=8),
        Rectangle(
          extent=DynamicSelect({{-78,20},{78,-88}}, {{-78,-88 + 176*fill_icon},{78,-88}}),
          pattern=LinePattern.None,
          lineColor={0,0,0},
          fillColor=DynamicSelect({0,128,255}, if showColors then dynColor else {0,128,255}),
          fillPattern=FillPattern.Solid,
          radius=6),
        Text(
          extent={{-150,134},{150,94}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName))}), Documentation(info="<html>
<p>Mixed liquid below a gas whose pressure is given, or that is closed in and gets compressed. The ports can be at any height, and the shape is chosen with <code>Geometry</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The gas has no temperature and no mass of its own, and none leaves through a port above the level. Its pressure is <code>p_surface</code>, or with <code>use_closedGas = true</code> follows <code>p_gas*V_gas^n_gas = constant</code>, whatever the temperature of the liquid.</li>
<li>The liquid has one temperature. Nothing evaporates at its surface.</li>
<li>A tank that runs empty or full stops the run with a message. With closed gas the pressure can leave the range of the medium first, and its message comes.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Give <code>heights</code> in the order of the connections. A new order of the connections does not change it.</li>
<li>A port above the level is at the pressure of the gas, and liquid can flow in. When liquid still leaves there, the run stops with a message. With <code>use_openings = true</code> the outflow gets smaller while the level passes the opening, and ends at its lower edge. A pump whose flow is given cannot be stopped by it: the pressure at the dry opening falls until the run stops.</li>
<li><code>use_closedGas = true</code>: the tank and its gas share the volume of the shape. The gas starts at <code>p_start</code>, also when a run is continued from an earlier result. For gas that is heated, added or let out, leave it <code>false</code> and connect a gas volume: its <code>V</code> is <code>tank.V_gas</code>, and <code>p_surface</code> is its pressure.</li>
<li>For a start at exactly <code>level_start</code> and <code>T_start</code>, set <code>massDynamics = FixedInitial</code>, and <code>p_start</code> equal to <code>p_surface</code> at the start.</li>
<li>The icon shows the level, and with <code>showColors = true</code> the temperature.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Volumes/ExpansionTank.html\">Tanks with a liquid level</a> (web page).</p>
</html>"));
end Tank;
