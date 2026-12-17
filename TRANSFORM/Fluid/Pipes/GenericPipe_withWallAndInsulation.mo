within TRANSFORM.Fluid.Pipes;
model GenericPipe_withWallAndInsulation "Pipe model with wall, insulation and heat loss to ambient"
  import Modelica.Fluid.Types.Dynamics;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
input SI.Length ths_wall[pipe.geometry.nV] "Wall thickness at each volume" annotation(Dialog(group="Inputs"));
input SI.Length ths_insulation[pipe.geometry.nV] "Insulation thickness at each volume" annotation(Dialog(group="Inputs"));
input SI.Temperature Ts_ambient[pipe.geometry.nV]=fill(293.15,pipe.geometry.nV) "Ambient temperature" annotation(Dialog(group="Inputs"));
input SI.CoefficientOfHeatTransfer alphas_ambient[pipe.geometry.nV] = fill(10,pipe.geometry.nV) "Heat transfer coefficient to the ambient" annotation(Dialog(group="Inputs"));
  // Geometry Model
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe
                                                                                      "Shape and dimensions"
    annotation (Dialog(group="Geometry"),choicesAllMatching=true);
  Geometry geometry "Shape and dimensions"
    annotation (Placement(transformation(extent={{-78,82},{-62,98}})));
  extends BaseClasses.GenericPipe_Record_multiSurface(
    final nV=pipe.geometry.nV,
    use_HeatTransfer=true);
  parameter Integer iVs[:]=fill(1, 0)
    "Volume of each side fluid port, e.g., {2,5,5}; empty = no side ports"
    annotation (Dialog(group="Side Fluid Ports"), Evaluate=true);
  // Fluid Conduction Model
  replaceable model FluidConduction =
      TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.None
    constrainedby TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.PartialFluidConduction
    "Heat conduction in the fluid between neighboring volumes" annotation (Dialog(group="Heat Transfer"),
      choicesAllMatching=true);
  input SI.Acceleration g_n=systemTF.g_n "Gravitational acceleration, from systemTF unless set here"
    annotation (Dialog(tab="Advanced", group="Inputs"));
  replaceable package Material_wall =
      TRANSFORM.Media.Solids.SS316                     constrainedby TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Wall material properties" annotation (choicesAllMatching=true);
  replaceable package Material_insulation =
      TRANSFORM.Media.Solids.FiberGlassGeneric                    constrainedby TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Insulation material properties" annotation (choicesAllMatching=true);
  // Initialization: Wall
  parameter Dynamics energyDynamics_wall=Dynamics.DynamicFreeInitial
    "Formulation of wall energy balances"
    annotation (Dialog(tab="Initialization: Wall", group="Dynamics"));
  parameter Dynamics energyDynamics_insulation=Dynamics.DynamicFreeInitial
    "Formulation of insulation energy balances"
    annotation (Dialog(tab="Initialization: Wall", group="Dynamics"));
  parameter SI.Temperature T_wall_start=Medium.T_default
    "Wall temperature" annotation (Dialog(tab="Initialization: Wall",
        group="Start Value: Temperature"));
  parameter SI.Temperature T_insulation_start=T_wall_start "Insulation temperature"
    annotation (Dialog(tab="Initialization: Wall", group="Start Value: Temperature"));
  GenericPipe_MultiTransferSurface
              pipe(
    iVs=iVs,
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
    lumpPressureAt=lumpPressureAt,
    redeclare model Geometry = Geometry,
    calc_Wb=calc_Wb) "Fluid in the pipe"
    annotation (Placement(transformation(extent={{-10,-90},{10,-70}})));
  Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium) "Fluid port a (design inlet)"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}}),
        iconTransformation(extent={{-110,-10},{-90,10}})));
  Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium) "Fluid port b (design outlet)"
    annotation (Placement(transformation(extent={{90,-10},{110,10}}),
        iconTransformation(extent={{90,-10},{110,10}})));
  // Visualization
  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
  parameter Boolean showDesignFlowDirection = true "= false to hide the flow direction arrow" annotation(Dialog(tab="Visualization"));
  extends TRANSFORM.Utilities.Visualizers.IconColorMap(showColors=systemTF.showColors, val_min=systemTF.val_min,val_max=systemTF.val_max, val=pipe.summary.T_effective);
  parameter Boolean use_heatPort_addWall = false "= true to add heat ports between wall and insulation" annotation(Dialog(group="Heat Transfer"));
  // Wall and insulation stand for those of all nParallel pipes: their length is nParallel times
  // the pipe's, so mass, conduction and outer area scale with nParallel (no heat flows along them).
  HeatAndMassTransfer.Volumes.SimpleWall_Cylinder wall[pipe.geometry.nV](
    length=pipe.geometry.dlengths*nParallel,
    r_inner={pipe.geometry.surfaceAreas[i, 1]/(pipe.geometry.dlengths[i]*2*
        Modelica.Constants.pi) for i in 1:pipe.geometry.nV},
    redeclare package Material = Material_wall,
    each energyDynamics=energyDynamics_wall,
    each T_start=T_wall_start,
    r_outer=ths_wall + wall.r_inner,
    each exposeState_a=true,
    Q_gen=Q_gen) "Pipe wall"     annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,-50})));
  HeatAndMassTransfer.Volumes.SimpleWall_Cylinder insulation[pipe.geometry.nV](
    length=pipe.geometry.dlengths*nParallel,
    r_inner=wall.r_outer,
    each exposeState_a=true,
    redeclare package Material = Material_insulation,
    each energyDynamics=energyDynamics_insulation,
    each T_start=T_insulation_start,
    r_outer=ths_insulation + wall.r_outer) "Insulation"
                        annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,-20})));
  HeatAndMassTransfer.Resistances.Heat.Convection convection[pipe.geometry.nV](alpha=
        alphas_ambient, surfaceArea=insulation.surfaceArea_outer) "Convection to the ambient"
    annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=90,
        origin={0,10})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature_multi boundary(nPorts=
        pipe.geometry.nV, use_port=true)
                          annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=90,
        origin={0,32})));
  Modelica.Blocks.Sources.RealExpression boundaryT[pipe.geometry.nV](y=
        Ts_ambient) annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=90,
        origin={0,60})));
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts_add[geometry.nV,
    geometry.nSurfaces - 1] if geometry.nSurfaces > 1 "Heat ports of the fluid's further surfaces"
    annotation (Placement(transformation(extent={{20,-80},{40,-60}}),
        iconTransformation(extent={{20,-10},{40,10}})));
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts_addWall[geometry.nV] if use_heatPort_addWall "Heat ports between wall and insulation" annotation (Placement(
        transformation(extent={{20,-46},{40,-26}}), iconTransformation(extent={{
            20,22},{40,42}})));
  input SI.HeatFlowRate Q_gen[geometry.nV]=zeros(geometry.nV) "Heat generated in the wall at each volume, all parallel pipes together" annotation(Dialog(group="Inputs"));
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
      color={0,127,255},
      thickness=0.5));
  connect(port_b, pipe.port_b) annotation (Line(
      points={{100,0},{100,0},{60,0},{60,-80},{10,-80}},
      color={0,127,255},
      thickness=0.5));
  connect(wall.port_a, pipe.heatPorts[:, 1])
    annotation (Line(points={{0,-60},{0,-75}}, color={191,0,0}));
  connect(boundary.port, convection.port_a)
    annotation (Line(points={{0,22},{0,17}}, color={191,0,0}));
  connect(boundaryT.y, boundary.T_ext)
    annotation (Line(points={{0,49},{0,36}}, color={0,0,127}));
  connect(wall.port_b, insulation.port_a)
    annotation (Line(points={{0,-40},{0,-30}}, color={191,0,0}));
  connect(insulation.port_b, convection.port_b) annotation (Line(points={{4.44089e-16,
          -10},{0,-10},{0,3}}, color={191,0,0}));
  connect(heatPorts_add, pipe.heatPorts[:,2:geometry.nSurfaces])
    annotation (Line(points={{30,-70},{0,-70},{0,-75}}, color={191,0,0}));
  connect(heatPorts_addWall, wall.port_b)
    annotation (Line(points={{30,-36},{0,-36},{0,-40}}, color={191,0,0}));
  annotation (defaultComponentName="pipe",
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
          fillColor={255,255,170},
          fillPattern=FillPattern.Backward),
        Rectangle(
          extent={{-90,-32},{90,-40}},
          lineColor={0,0,0},
          fillColor={255,255,170},
          fillPattern=FillPattern.Backward),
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
          visible=DynamicSelect(true,showDesignFlowDirection)),
        Rectangle(
          extent={{-90,-24},{90,-32}},
          lineColor={0,0,0},
          fillColor={95,95,95},
          fillPattern=FillPattern.Backward),
        Rectangle(
          extent={{-90,32},{90,24}},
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
          pattern=LinePattern.Dash)}),                           Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>A <a href=\"modelica://TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface\">GenericPipe_MultiTransferSurface</a> inside a cylindrical wall and an insulation that loses heat to the ambient by convection. Around each fluid volume, wall and insulation have one temperature each, and no heat flows along them. For a wall with a temperature profile, or with heat ports on the outside, use <a href=\"modelica://TRANSFORM.Fluid.Pipes.GenericPipe_withWall\">GenericPipe_withWall</a> or <a href=\"modelica://TRANSFORM.Fluid.Pipes.GenericPipe_withWallx2\">GenericPipe_withWallx2</a>.</p>
<h4>Use</h4>
<ul>
<li><code>T_wall_start</code> does not follow the start temperature of the fluid: set it too.</li>
<li>The wall is a cylinder whose inside has the area of the first heat transfer surface. For a channel that is not round, choose the thicknesses so that the wall has the right mass.</li>
<li>With <code>nParallel</code> above 1, wall and insulation stand for those of all pipes together: their <code>length</code> is <code>nParallel</code> times that of the pipe, and <code>Q_gen</code> is the heat of all walls.</li>
</ul>
</html>"));
end GenericPipe_withWallAndInsulation;
