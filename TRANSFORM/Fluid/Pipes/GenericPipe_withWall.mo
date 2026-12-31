within TRANSFORM.Fluid.Pipes;
model GenericPipe_withWall "Pipe model with one cylindrical wall, 2-D conduction"
  import Modelica.Fluid.Types.Dynamics;
  import TRANSFORM.Math.linspace_2Dedge;
  import TRANSFORM.Math.linspaceRepeat_2Dedge;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  //extends TRANSFORM.Fluid.Pipes.ClosureModels.Geometry.PipeWithWallIcons;
  // Geometry Model
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.StraightPipe
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wall.PartialPipeWithWall
                                                                                      "Shape and dimensions"
    annotation (Dialog(group="Geometry"),choicesAllMatching=true);
  Geometry geometry "Shape and dimensions"
    annotation (Placement(transformation(extent={{-78,82},{-62,98}})));
  extends BaseClasses.GenericPipe_Record_multiSurface(
    final nV=pipe.geometry.nV,
    use_HeatTransfer=true);
  input SI.Acceleration g_n=systemTF.g_n "Gravitational acceleration"
    annotation (Dialog(tab="Advanced", group="Inputs"));
  replaceable package Material =
      TRANSFORM.Media.Solids.SS316                     constrainedby TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Wall material properties" annotation (choicesAllMatching=true);
  parameter Boolean counterCurrent=false "= true to reverse the order of heatPorts along the pipe";
  parameter Boolean use_HeatTransferOuter=false "= true to add heat ports at the outer wall, false adiabatic" annotation (Dialog(group="Heat Transfer"));
  parameter Integer iVs[:]=fill(1, 0)
    "Volume of each side fluid port, e.g., {2,5,5}; empty = no side ports"
    annotation (Dialog(group="Side Fluid Ports"), Evaluate=true);
  // Fluid Conduction Model
  replaceable model FluidConduction =
      TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.None
    constrainedby TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.PartialFluidConduction
    "Heat conduction in the fluid between neighboring volumes" annotation (Dialog(group="Heat Transfer"),
      choicesAllMatching=true);
  final parameter Integer nVs[2](each min=1) = {geometry.nR,geometry.nZ}
    "# of wall volumes {radial, axial}";
  // Initialization: Wall
  parameter Dynamics energyDynamics_wall=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Dialog(tab="Initialization: Wall", group="Dynamics"));
  parameter SI.Temperature Ts_start_wall[nVs[1],nVs[2]]=linspace_2Dedge(
      T_a1_start,
      T_b1_start,
      T_a2_start,
      T_b2_start,
      nVs[1],
      nVs[2]) "Temperature" annotation (Dialog(
        tab="Initialization: Wall", group="Start Value: Temperature"));
  parameter SI.Temperature T_a1_start=Material.T_reference
    "Temperature at the inner face of the wall" annotation (Dialog(tab="Initialization: Wall",
        group="Start Value: Temperature"));
  parameter SI.Temperature T_b1_start=T_a1_start "Temperature at the outer face of the wall"
    annotation (Dialog(tab="Initialization: Wall", group="Start Value: Temperature"));
  parameter SI.Temperature T_a2_start=0.5*(T_a1_start + T_b1_start)
    "Temperature at the port_a end of the wall" annotation (Dialog(tab="Initialization: Wall",
        group="Start Value: Temperature"));
  parameter SI.Temperature T_b2_start=T_a2_start "Temperature at the port_b end of the wall"
    annotation (Dialog(tab="Initialization: Wall", group="Start Value: Temperature"));
  // Advanced
  parameter Boolean exposeState_outerWall=false
    "= true to define T at the outer wall, false to define Q_flow" annotation (Dialog(group=
         "Model Structure", tab="Advanced"));
  replaceable model InternalHeatModel_wall =
      TRANSFORM.HeatAndMassTransfer.DiscretizedModels.BaseClasses.Dimensions_2.GenericHeatGeneration
    constrainedby TRANSFORM.HeatAndMassTransfer.DiscretizedModels.BaseClasses.Dimensions_2.PartialInternalHeatGeneration
    "Internal heat generation" annotation (Dialog(group="Heat Transfer"),
      choicesAllMatching=true);
  GenericPipe_MultiTransferSurface
              pipe(
    nParallel=nParallel,
    redeclare package Medium = Medium,
    redeclare model FlowModel = FlowModel,
    use_HeatTransfer=use_HeatTransfer,
    redeclare model HeatTransfer = HeatTransfer,
    redeclare model InternalHeatGen = InternalHeatGen,
    redeclare model FluidConduction = FluidConduction,
    energyDynamics=energyDynamics,
    massDynamics=massDynamics,
    traceDynamics=traceDynamics,
    ps_start=ps_start,
    use_Ts_start=use_Ts_start,
    Ts_start=Ts_start,
    hs_start=hs_start,
    Xs_start=Xs_start,
    Cs_start=Cs_start,
    p_a_start=p_a_start,
    p_b_start=p_b_start,
    T_a_start=T_a_start,
    T_b_start=T_b_start,
    h_a_start=h_a_start,
    h_b_start=h_b_start,
    X_a_start=X_a_start,
    X_b_start=X_b_start,
    C_a_start=C_a_start,
    C_b_start=C_b_start,
    m_flow_a_start=m_flow_a_start,
    m_flow_b_start=m_flow_b_start,
    m_flows_start=m_flows_start,
    momentumDynamics=momentumDynamics,
    exposeState_a=exposeState_a,
    exposeState_b=exposeState_b,
    g_n=g_n,
    useInnerPortProperties=useInnerPortProperties,
    useLumpedPressure=useLumpedPressure,
    use_slipMass=use_slipMass,
    lumpPressureAt=lumpPressureAt,
    redeclare model Geometry = Geometry,
    calc_Wb=calc_Wb,
    iVs=iVs) "Fluid in the pipe"
    annotation (Placement(transformation(extent={{-10,-90},{10,-70}})));
  HeatAndMassTransfer.DiscretizedModels.Conduction_2D wall(
    redeclare package Material = Material,
    nParallel=nParallel,
    redeclare model InternalHeatModel = InternalHeatModel_wall,
    energyDynamics=energyDynamics_wall,
    Ts_start=Ts_start_wall,
    T_a1_start=T_a1_start,
    T_b1_start=T_b1_start,
    T_a2_start=T_a2_start,
    T_b2_start=T_b2_start,
    redeclare model Geometry =
        HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_2D_r_z (
        nR=geometry.nR,
        nZ=geometry.nZ,
        r_outer=wall.geometry.r_inner + sum(geometry.ths_wall)/geometry.nV,
        length_z=sum(geometry.dlengths),
        drs=geometry.drs,
        dzs=geometry.dzs,
        r_inner=geometry.r_inner),
    exposeState_b1=exposeState_outerWall,
    exposeState_a2=exposeState_a,
    exposeState_b2=exposeState_b,
    exposeState_a1=if pipe.heatTransfer.flagIdeal == 1 then false else true) "Pipe wall"
                                                           annotation (
      Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=90,
        origin={0,-20})));
  Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium) "Fluid port a (design inlet)"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}}),
        iconTransformation(extent={{-110,-10},{-90,10}})));
  Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium) "Fluid port b (design outlet)"
    annotation (Placement(transformation(extent={{90,-10},{110,10}}),
        iconTransformation(extent={{90,-10},{110,10}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic adiabatic_a[geometry.nR]
    annotation (Placement(transformation(extent={{-60,-44},{-40,-24}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic adiabatic_b[geometry.nR]
    annotation (Placement(transformation(extent={{60,-44},{40,-24}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic adiabatic_outer[
    geometry.nZ]                                                    if not use_HeatTransferOuter
    annotation (Placement(transformation(extent={{60,-8},{40,12}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.CounterFlow counterFlow(
      counterCurrent=counterCurrent, n=geometry.nZ)
                                       if use_HeatTransferOuter annotation (
      Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,18})));
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts[geometry.nZ] if use_HeatTransferOuter "Heat ports at the outer face of the wall"
    annotation (Placement(transformation(extent={{-10,34},{10,54}}),
        iconTransformation(extent={{-10,40},{10,60}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic adiabatic_inner[
    geometry.nZ]                                                    if not use_HeatTransfer
    annotation (Placement(transformation(extent={{60,-62},{40,-42}})));
  // Visualization
  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
  parameter Boolean showDesignFlowDirection = true "= false to hide the flow direction arrow" annotation(Dialog(tab="Visualization"));
  extends TRANSFORM.Utilities.Visualizers.IconColorMap(showColors=systemTF.showColors, val_min=systemTF.val_min,val_max=systemTF.val_max, val=pipe.summary.T_effective);
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts_add[geometry.nZ,
    geometry.nSurfaces - 1] if geometry.nSurfaces > 1 "Heat ports of the fluid's further surfaces"
    annotation (Placement(transformation(extent={{20,-80},{40,-60}}),
        iconTransformation(extent={{20,-10},{40,10}})));
  Interfaces.FluidPort_State fluidPorts[size(iVs, 1)](redeclare each package Medium = Medium)
    "Side fluid ports at the volume states"
    annotation (Placement(visible=size(iVs, 1) > 0, transformation(extent={{-6,-110},{14,-90}}),
        iconTransformation(extent={{30,40},{50,60}})));
equation
  // Only one connection allowed to a port to avoid unwanted ideal mixing. The connection to the inner pipe
  // counts as one, and the inner pipe's own check sees only that one.
  for q in 1:size(iVs, 1) loop
    assert(cardinality(fluidPorts[q]) <= 2, "
each fluidPorts[q] of the pipe shall at most be connected to one component.
If two or more connections are present, ideal mixing takes
place with these connections, outside the volume, which is usually
not the intention of the modeller. Add another entry to iVs for
another port on that volume.
");
  end for;
  connect(fluidPorts, pipe.fluidPorts)
    annotation (Line(points={{4,-100},{4,-75}}, color={0,127,255}));
  connect(port_a, pipe.port_a) annotation (Line(
      points={{-100,0},{-60,0},{-60,-80},{-10,-80}},
      color={0,127,255}));
  connect(port_b, pipe.port_b) annotation (Line(
      points={{100,0},{60,0},{60,-80},{10,-80}},
      color={0,127,255}));
  connect(wall.port_a1, pipe.heatPorts[:,1]) annotation (Line(
      points={{0,-30},{0,-75}},
      color={191,0,0}));
  connect(wall.port_a2, adiabatic_a.port) annotation (Line(
      points={{-10,-20},{-20,-20},{-20,-34},{-40,-34}},
      color={191,0,0}));
  connect(adiabatic_b.port, wall.port_b2) annotation (Line(
      points={{40,-34},{20,-34},{20,-20},{10,-20}},
      color={191,0,0}));
  connect(adiabatic_outer.port, wall.port_b1) annotation (Line(
      points={{40,2},{0,2},{0,-10}},
      color={191,0,0}));
  connect(counterFlow.port_a, wall.port_b1) annotation (Line(
      points={{0,8},{0,-10}},
      color={191,0,0}));
  connect(counterFlow.port_b, heatPorts) annotation (Line(
      points={{0,28},{0,44}},
      color={191,0,0}));
  connect(adiabatic_inner.port, wall.port_a1) annotation (Line(
      points={{40,-52},{0,-52},{0,-30}},
      color={191,0,0}));
  connect(heatPorts_add, pipe.heatPorts[:,2:geometry.nSurfaces])
    annotation (Line(points={{30,-70},{0,-70},{0,-75}}, color={191,0,0}));
  annotation (defaultComponentName="pipe",
  Documentation(info="<html>
<p>A <a href=\"modelica://TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface\">GenericPipe_MultiTransferSurface</a> inside a cylindrical wall (<code>Conduction_2D</code>), the wall's inner face joined to the fluid's first heat transfer surface. The side fluid ports <code>fluidPorts</code> (<code>iVs</code>, the volume of each port) and the heat conduction in the fluid (<code>FluidConduction</code>) are those of the inner pipe, as described on its page.</p>
<h4>Use</h4>
<ul>
<li>The <code>heatPorts</code> are on the outer face of the wall, and their heat flow is that of all <code>nParallel</code> pipes together.</li>
<li>The start temperatures of the wall do not follow those of the fluid: set <code>T_a1_start</code>, or the wall starts from the reference temperature of its material. The other values follow it unless you set them. With one radial node in a wall of several volumes, only the values at the two ends, <code>T_a2_start</code> and <code>T_b2_start</code>, are used.</li>
<li><code>nR</code> of <code>Geometry</code> is the number of radial nodes. Give a thick wall several: with one, the default, its steady heat flow is wrong.</li>
<li><code>HeatTransfer</code> is <code>Ideal</code> by default, with the inner face as hot as the fluid.</li>
<li>The two ends of the wall are adiabatic: no heat flows along the wall into the next pipe.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Pipes/GenericPipe_withWall.html\">Pipe with walls and insulation</a> (web page).</p>
</html>"),
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Ellipse(
          extent={{-92,30},{-108,-30}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_a),
        Ellipse(
          extent={{108,30},{92,-30}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_b),
        Ellipse(
          extent={{8,30},{-8,-30}},
          lineColor={191,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_outerWall,
          origin={0,50},
          rotation=90),
        Rectangle(
          extent={{-90,40},{90,-40}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor=DynamicSelect({0,127,255}, if showColors then dynColor else {0,127,255})),
        Ellipse(
          extent={{-65,5},{-55,-5}},
          lineColor={0,0,0},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-5,5},{5,-5}},
          lineColor={0,0,0},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{55,5},{65,-5}},
          lineColor={0,0,0},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-90,40},{90,32}},
          lineColor={0,0,0},
          fillColor={95,95,95},
          fillPattern=FillPattern.Backward),
        Rectangle(
          extent={{-90,-32},{90,-40}},
          lineColor={0,0,0},
          fillColor={95,95,95},
          fillPattern=FillPattern.Backward),
        Line(
          points={{-30,40},{-30,-40}},
          color={0,0,0},
          pattern=LinePattern.Dash),
        Line(
          points={{30,40},{30,-40}},
          color={0,0,0},
          pattern=LinePattern.Dash),
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true,showName)),
        Polygon(
          points={{20,-45},{60,-60},{20,-75},{20,-45}},
          lineColor={0,128,255},
          smooth=Smooth.None,
          fillColor={0,128,255},
          fillPattern=FillPattern.Solid,
          visible=DynamicSelect(true,showDesignFlowDirection)),
        Polygon(
          points={{20,-50},{50,-60},{20,-70},{20,-50}},
          lineColor={255,255,255},
          smooth=Smooth.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=DynamicSelect(true,showDesignFlowDirection)),
        Line(
          points={{55,-60},{-60,-60}},
          color={0,128,255},
          smooth=Smooth.None,
          visible=DynamicSelect(true,showDesignFlowDirection))}),Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end GenericPipe_withWall;
