within TRANSFORM.Fluid.Volumes.BaseClasses;
model PartialSimpleVolume "Base two-port volume model without port equations"
  Interfaces.FluidPort_State port_a(redeclare package Medium = Medium) "Fluid port a"
    annotation (Placement(transformation(extent={{-70,-10},{-50,10}}),
        iconTransformation(extent={{-70,-10},{-50,10}})));
  Interfaces.FluidPort_State port_b(redeclare package Medium = Medium) "Fluid port b"
    annotation (Placement(transformation(extent={{50,-10},{70,10}}),
        iconTransformation(extent={{50,-10},{70,10}})));
  extends BaseClasses.PartialVolume(
    final V=geometry.V,
    mb=port_a.m_flow + port_b.m_flow,
    Ub=port_a.m_flow*actualStream(port_a.h_outflow) + port_b.m_flow*
        actualStream(port_b.h_outflow) + Q_flow_internal + Q_gen,
    mXib=port_a.m_flow*actualStream(port_a.Xi_outflow) + port_b.m_flow*
        actualStream(port_b.Xi_outflow),
    mCb=port_a.m_flow*actualStream(port_a.C_outflow) + port_b.m_flow*
        actualStream(port_b.C_outflow) + mC_flow_internal + mC_gen);

  // Geometry Model
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume
    "Shape and dimensions" annotation (Dialog(group="Geometry"), choicesAllMatching=true);

  Geometry geometry "Shape and dimensions"
    annotation (Placement(transformation(extent={{-78,82},{-62,98}})));

  input SI.Acceleration g_n=systemTF.g_n "Gravitational acceleration"
    annotation (Dialog(tab="Advanced", group="Inputs"));
  parameter Boolean use_HeatPort=false "= true to add a heat port"
    annotation (Dialog(tab="Advanced", group="Heat Transfer"), Evaluate=true);
  input SI.HeatFlowRate Q_gen=0 "Internal heat generation"
    annotation (Dialog(tab="Advanced", group="Heat Transfer"));
  parameter Boolean use_TraceMassPort=false "= true to add a trace mass port"
    annotation (Dialog(tab="Advanced", group="Trace Mass Transfer"), Evaluate=true);
  parameter Real MMs[Medium.nC]=fill(1, Medium.nC)
    "Molar mass [kg/mol], or atoms per mole if C counts atoms" annotation (Dialog(
      tab="Advanced",
      group="Trace Mass Transfer",
      enable=use_TraceMassPort));
  input SItf.ExtraPropertyFlowRate mC_gen[Medium.nC]=fill(0, Medium.nC)
    "Internal trace mass generation"
    annotation (Dialog(tab="Advanced", group="Trace Mass Transfer"));

  HeatAndMassTransfer.Interfaces.HeatPort_State heatPort(T=medium.T, Q_flow=
        Q_flow_internal) if use_HeatPort "Heat port at the fluid temperature"
        annotation (Placement(transformation(
          extent={{-10,-70},{10,-50}}), iconTransformation(extent={{-10,-70},{10,
            -50}})));
  HeatAndMassTransfer.Interfaces.MolePort_State traceMassPort(
    nC=Medium.nC,
    C=C .* medium.d ./ MMs,
    n_flow=mC_flow_internal ./ MMs) if use_TraceMassPort "Trace substance port at the fluid concentration" annotation (Placement(
        transformation(extent={{30,-50},{50,-30}}), iconTransformation(extent={{
            30,-50},{50,-30}})));

  // Visualization
  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));

protected
  SI.HeatFlowRate Q_flow_internal;
  SItf.ExtraPropertyFlowRate mC_flow_internal[Medium.nC];

equation
  assert(V > 0 or energyDynamics == Modelica.Fluid.Types.Dynamics.SteadyState and massDynamics == Modelica.Fluid.Types.Dynamics.SteadyState,
    "The volume is zero, so it stores neither mass nor energy. Give the geometry of this volume its size.", AssertionLevel.warning);

  if not use_HeatPort then
    Q_flow_internal = 0;
  end if;
  if not use_TraceMassPort then
    mC_flow_internal = zeros(Medium.nC);
  end if;

  // Define boundary conditions in extending class.
  // Boundary Conditions
  //   port_a.p = medium.p + medium.d*g_n*0.5*geometry.dheight;
  //   port_b.p = medium.p - medium.d*g_n*0.5*geometry.dheight;
  //   port_a.h_outflow = medium.h;
  //   port_b.h_outflow = medium.h;
  //   port_a.Xi_outflow = medium.Xi;
  //   port_b.Xi_outflow = medium.Xi;
  //   port_a.C_outflow = C;
  //   port_b.C_outflow = C;

  annotation (
    defaultComponentName="volume",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
                                           Text(
          extent={{-151,104},{149,64}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName)),               Ellipse(
          extent={{60,60},{-60,-60}},
          lineColor={0,0,0},
          fillColor=DynamicSelect({0,128,255}, if showColors then dynColor
               else {0,128,255}),
          fillPattern=FillPattern.Sphere)}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of a well-mixed fluid volume with two ports, such as <code>MoistureSeparator</code>. It adds to <code>PartialVolume</code> the ports, a geometry, the flows through the ports in the balances of mass, energy, species and trace substances, and heat and trace substances from outside.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The class gives the ports no pressure and no outflow properties: alone it has too few equations.</li>
</ul>
<h4>Use</h4>
<ul>
<li>An extending class sets <code>p</code>, <code>h_outflow</code>, <code>Xi_outflow</code> and <code>C_outflow</code> of both ports. The comment at the end of the equations shows them for a mixed volume whose <code>port_b</code> is <code>geometry.dheight</code> above <code>port_a</code>.</li>
<li><code>use_HeatPort</code> adds a port at the fluid temperature and <code>Q_gen</code> a heat source; <code>use_TraceMassPort</code> and <code>mC_gen</code> do the same for trace substances. <code>MMs</code> turns their mass into the moles of the port.</li>
</ul>
</html>"));
end PartialSimpleVolume;
