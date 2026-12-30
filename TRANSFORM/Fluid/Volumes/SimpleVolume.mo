within TRANSFORM.Fluid.Volumes;
model SimpleVolume "Well-mixed fluid volume model with two ports"

    Interfaces.FluidPort_State port_a(redeclare package Medium = Medium) "Fluid port a, below port_b by geometry.dheight"
      annotation (Placement(transformation(extent={{-70,-10},{-50,10}}),
          iconTransformation(extent={{-70,-10},{-50,10}})));
    Interfaces.FluidPort_State port_b(redeclare package Medium = Medium) "Fluid port b, above port_a by geometry.dheight"
      annotation (Placement(transformation(extent={{50,-10},{70,10}}),
          iconTransformation(extent={{50,-10},{70,10}})));
    extends BaseClasses.PartialVolume(
      final V=geometry.V,
      mb=port_a.m_flow + port_b.m_flow,
      // Written out. With actualStream a volume that stores nothing stops in OpenModelica where a flow reverses; with
      // semiLinear Dymola cannot translate a gas mixture behind an ElevationChange. noEvent: this balance makes no event where a flow reverses.
      Ub=smooth(0, noEvent(port_a.m_flow*(if port_a.m_flow > 0 then inStream(port_a.h_outflow) else medium.h))) +
          smooth(0, noEvent(port_b.m_flow*(if port_b.m_flow > 0 then inStream(port_b.h_outflow) else medium.h))) + Q_flow_internal + Q_gen,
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
      annotation (Placement(transformation(extent={{-10,-70},{10,-50}}),
          iconTransformation(extent={{-10,-70},{10,-50}})));
    HeatAndMassTransfer.Interfaces.MolePort_State traceMassPort(
      nC=Medium.nC,
      C=C .* medium.d ./ MMs,
      n_flow=mC_flow_internal ./ MMs) if use_TraceMassPort "Trace substance port at the fluid concentration"
      annotation (Placement(transformation(extent={{30,-50},{50,-30}}),
          iconTransformation(extent={{30,-50},{50,-30}})));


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
  // Boundary Conditions
  port_a.p = medium.p + medium.d*g_n*0.5*geometry.dheight;
  port_b.p = medium.p - medium.d*g_n*0.5*geometry.dheight;
  port_a.h_outflow = medium.h;
  port_b.h_outflow = medium.h;
  port_a.Xi_outflow = medium.Xi;
  port_b.Xi_outflow = medium.Xi;
  port_a.C_outflow = C;
  port_b.C_outflow = C;
  annotation (
    defaultComponentName="volume",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Ellipse(
          extent={{60,60},{-60,-60}},
          lineColor={0,0,0},
          fillColor=DynamicSelect({0,128,255}, if showColors then dynColor
               else {0,128,255}),
          fillPattern=FillPattern.Sphere), Text(
          extent={{-151,104},{149,64}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName))}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Well-mixed fluid volume with two ports and no flow resistance. The pressure in the volume is the one at mid-height: the ports differ from it by the static head over half of <code>geometry.dheight</code>. <code>SimpleVolume_1Port</code> has one port, <code>MixingVolume</code> takes any number of connections, and <code>BaseClasses.PartialVolume</code> holds what the volumes share.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Volumes/SimpleVolume.html\">Mixed fluid volume</a> (web page).</p>
</html>"));
end SimpleVolume;
