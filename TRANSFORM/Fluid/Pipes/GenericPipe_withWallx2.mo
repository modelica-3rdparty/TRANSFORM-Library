within TRANSFORM.Fluid.Pipes;
model GenericPipe_withWallx2 "Pipe model with two concentric walls, 2-D conduction"
  import Modelica.Fluid.Types.Dynamics;
  import TRANSFORM.Math.linspace_2Dedge;
  import TRANSFORM.Math.linspaceRepeat_2Dedge;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  //extends TRANSFORM.Fluid.Pipes.ClosureModels.Geometry.PipeWithWallIcons;
  // Geometry Model
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wallx2.StraightPipe
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.Pipe_Wallx2.PartialPipeWithWall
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
  input SI.Acceleration g_n=systemTF.g_n "Gravitational acceleration"
    annotation (Dialog(tab="Advanced", group="Inputs"));
  replaceable package Material =
      TRANSFORM.Media.Solids.SS316                     constrainedby TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Inner wall material properties" annotation (choicesAllMatching=true);
  replaceable package Material_2 =
      Material                     constrainedby TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Second wall material properties" annotation (choicesAllMatching=true);
  parameter Boolean counterCurrent=false "= true to reverse the order of heatPorts along the pipe";
  parameter Boolean use_HeatTransferOuter=false "= true to add heat ports at the outer wall, false adiabatic" annotation (Dialog(group="Heat Transfer"));
  final parameter Integer nVs[3](each min=1) = {geometry.nR,geometry.nZ,geometry.nR_2}
    "# of wall volumes {radial, axial, radial of second wall}";
  // Initialization: Wall
  parameter Dynamics energyDynamics_wall=Dynamics.DynamicFreeInitial
    "Formulation of inner wall energy balances"
    annotation (Dialog(tab="Initialization: Wall", group="Dynamics"));
  parameter SI.Temperature Ts_start_wall[nVs[1],nVs[2]]=linspace_2Dedge(
      T_a1_start,
      T_b1_start,
      T_a2_start,
      T_b2_start,
      nVs[1],
      nVs[2]) "Temperature of the inner wall" annotation (Dialog(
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
  // Initialization: Wall_2
  parameter Dynamics energyDynamics_wall_2=energyDynamics_wall
    "Formulation of second wall energy balances"
    annotation (Dialog(tab="Initialization: Wall", group="Dynamics"));
  parameter SI.Temperature Ts_start_wall_2[nVs[3],nVs[2]]=linspace_2Dedge(
      T_a1_start_2,
      T_b1_start_2,
      T_a2_start_2,
      T_b2_start_2,
      nVs[3],
      nVs[2]) "Temperature of the second wall" annotation (Dialog(
        tab="Initialization: Wall", group="Start Value: Temperature"));
  parameter SI.Temperature T_a1_start_2=T_a1_start
    "Temperature at the inner face of the second wall" annotation (Dialog(tab="Initialization: Wall",
        group="Start Value: Temperature"));
  parameter SI.Temperature T_b1_start_2=T_a1_start_2 "Temperature at the outer face of the second wall"
    annotation (Dialog(tab="Initialization: Wall", group="Start Value: Temperature"));
  // As in the first wall once a temperature of the second is given; without one it follows the first wall
  parameter SI.Temperature T_a2_start_2=if abs(T_a1_start_2 - T_a1_start) + abs(T_b1_start_2 - T_a1_start) > 0 then 0.5*(T_a1_start_2 + T_b1_start_2) else T_a2_start
    "Temperature at the port_a end of the second wall" annotation (Dialog(tab="Initialization: Wall",
        group="Start Value: Temperature"));
  parameter SI.Temperature T_b2_start_2=T_a2_start_2 "Temperature at the port_b end of the second wall"
    annotation (Dialog(tab="Initialization: Wall", group="Start Value: Temperature"));
  // Advanced
  parameter Boolean exposeState_outerWall=false
    "= true to define T at the outer wall, false to define Q_flow" annotation (Dialog(group=
         "Model Structure", tab="Advanced"));
  replaceable model InternalHeatModel_wall =
      TRANSFORM.HeatAndMassTransfer.DiscretizedModels.BaseClasses.Dimensions_2.GenericHeatGeneration
    constrainedby TRANSFORM.HeatAndMassTransfer.DiscretizedModels.BaseClasses.Dimensions_2.PartialInternalHeatGeneration
    "Internal heat generation in the inner wall" annotation (Dialog(group="Heat Transfer"),
      choicesAllMatching=true);
  replaceable model InternalHeatModel_wall_2 =
      TRANSFORM.HeatAndMassTransfer.DiscretizedModels.BaseClasses.Dimensions_2.GenericHeatGeneration
    constrainedby TRANSFORM.HeatAndMassTransfer.DiscretizedModels.BaseClasses.Dimensions_2.PartialInternalHeatGeneration
    "Internal heat generation in the second wall" annotation (Dialog(group="Heat Transfer"),
      choicesAllMatching=true);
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
    use_slipMass=use_slipMass,
    lumpPressureAt=lumpPressureAt,
    redeclare model Geometry = Geometry,
    calc_Wb=calc_Wb) "Fluid in the pipe"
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
        r_outer=wall.geometry.r_inner + sum(geometry.drs)/geometry.nZ,
        length_z=sum(geometry.dlengths),
        drs=geometry.drs,
        dzs=geometry.dzs,
        r_inner=geometry.r_inner),
    exposeState_a2=exposeState_a,
    exposeState_b2=exposeState_b,
    exposeState_a1=if pipe.heatTransfer.flagIdeal == 1 then false else true,
    // No state between walls that touch in some volume. With one radial node the state is at one face only: that of the pipe,
    // unless its heat transfer is ideal
    exposeState_b1=not idealContact and min(Rc_pps) > Modelica.Constants.eps and (geometry.nR > 1 or pipe.heatTransfer.flagIdeal == 1)) "Inner wall"                       annotation (
      Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=90,
        origin={0,-34})));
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
    annotation (Placement(transformation(extent={{60,16},{40,36}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.CounterFlow counterFlow(
      counterCurrent=counterCurrent, n=geometry.nZ)
                                       if use_HeatTransferOuter annotation (
      Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,40})));
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts[geometry.nZ] if use_HeatTransferOuter "Heat ports at the outer face of the second wall"
    annotation (Placement(transformation(extent={{-10,54},{10,74}}),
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
  HeatAndMassTransfer.DiscretizedModels.Conduction_2D wall_2(
    nParallel=nParallel,
    exposeState_b1=exposeState_outerWall,
    exposeState_a2=exposeState_a,
    exposeState_b2=exposeState_b,
    Ts_start=Ts_start_wall_2,
    T_a1_start=T_a1_start_2,
    T_b1_start=T_b1_start_2,
    T_a2_start=T_a2_start_2,
    T_b2_start=T_b2_start_2,
    energyDynamics=energyDynamics_wall_2,
    redeclare model Geometry =
        HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_2D_r_z (
        nZ=geometry.nZ,
        length_z=sum(geometry.dlengths),
        nR=geometry.nR_2,
        r_outer=wall_2.geometry.r_inner + sum(geometry.drs_2)/geometry.nZ,
        drs=geometry.drs_2,
        dzs=geometry.dzs_2,
        r_inner=wall.geometry.r_outer,
        rs_inner=rs_inner_wall_2),
    redeclare model InternalHeatModel = InternalHeatModel_wall_2,
    redeclare package Material = Material_2,
    exposeState_a1=true) "Second (outer) wall"
    annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=90,
        origin={0,10})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic adiabatic_a1[geometry.nR_2]
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic adiabatic_b1[geometry.nR_2]
    annotation (Placement(transformation(extent={{60,-10},{40,10}})));
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts_addWall[geometry.nV] if use_heatPort_addWall "Heat ports at the outer face of the inner wall" annotation (Placement(
        transformation(extent={{20,-26},{40,-6}}),  iconTransformation(extent={{
            20,22},{40,42}})));
  parameter Boolean use_heatPort_addWall = false "= true to add heat ports between the two walls" annotation(Dialog(group="Heat Transfer"));
  HeatAndMassTransfer.Resistances.Heat.Contact contact[geometry.nZ](surfaceArea=
       nParallel*wall.geometry.crossAreas_1[end, :], Rc_pp=Rc_pps + dRc_pps)
                                                         if not idealContact "Contact resistance between the two walls"
                                                        annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,-12})));
  parameter SI.ThermalInsulance Rc_pps[geometry.nZ]=zeros(geometry.nZ)
    "Contact resistance between the walls, per area" annotation(Dialog(tab="Advanced"));
  input SI.ThermalInsulance dRc_pps[geometry.nZ]=zeros(geometry.nZ) "Change in Rc_pps" annotation(Dialog(group="Inputs",tab="Advanced"));
  final parameter Boolean idealContact = if sum(Rc_pps) < Modelica.Constants.eps then true else false "= true if the walls touch without contact resistance";
  SI.Length rs_inner_wall_2[geometry.nZ] "Inner radii of the second wall, the outer ones of the first";
  Interfaces.FluidPort_State fluidPorts[size(iVs, 1)](redeclare each package Medium = Medium)
    "Side fluid ports at the volume states"
    annotation (Placement(visible=size(iVs, 1) > 0, transformation(extent={{-6,-110},{14,-90}}),
        iconTransformation(extent={{30,40},{50,60}})));
equation
  // An equation, not a binding with an iterator, with which the wall can lose its start temperatures
  for k in 1:geometry.nZ loop
    rs_inner_wall_2[k] = geometry.r_inner + sum({geometry.drs[j, k] for j in 1:geometry.nR});
  end for;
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
      points={{-6.66134e-16,-44},{-6.66134e-16,-58},{0,-58},{0,-75}},
      color={191,0,0}));
  connect(wall.port_a2, adiabatic_a.port) annotation (Line(
      points={{-10,-34},{-40,-34}},
      color={191,0,0}));
  connect(adiabatic_b.port, wall.port_b2) annotation (Line(
      points={{40,-34},{10,-34}},
      color={191,0,0}));
  connect(counterFlow.port_b, heatPorts) annotation (Line(
      points={{6.66134e-16,50},{6.66134e-16,58},{0,58},{0,64}},
      color={191,0,0}));
  connect(adiabatic_inner.port, wall.port_a1) annotation (Line(
      points={{40,-52},{-6.66134e-16,-52},{-6.66134e-16,-44}},
      color={191,0,0}));
  connect(heatPorts_add, pipe.heatPorts[:,2:geometry.nSurfaces])
    annotation (Line(points={{30,-70},{0,-70},{0,-75}}, color={191,0,0}));
  connect(adiabatic_outer.port, wall_2.port_b1)
    annotation (Line(points={{40,26},{0,26},{0,20}}, color={191,0,0}));
  connect(counterFlow.port_a, wall_2.port_b1)
    annotation (Line(points={{0,30},{0,20}}, color={191,0,0}));
  connect(adiabatic_b1.port, wall_2.port_b2)
    annotation (Line(points={{40,0},{20,0},{20,10},{10,10}}, color={191,0,0}));
  connect(adiabatic_a1.port, wall_2.port_a2) annotation (Line(points={{-40,0},{-20,
          0},{-20,10},{-10,10}}, color={191,0,0}));
  connect(heatPorts_addWall, wall.port_b1) annotation (Line(points={{30,-16},{20,
          -16},{20,-24},{0,-24}}, color={191,0,0}));
  if idealContact then
  connect(wall.port_b1, wall_2.port_a1)
    annotation (Line(points={{0,-24},{0,0}}, color={191,0,0}));
    else
  connect(contact.port_b, wall_2.port_a1)
    annotation (Line(points={{0,-5},{0,0}}, color={191,0,0}));
  connect(contact.port_a, wall.port_b1)
    annotation (Line(points={{0,-19},{0,-24}}, color={191,0,0}));
  end if;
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
          visible=DynamicSelect(true,showDesignFlowDirection)),
        Rectangle(
          extent={{-90,40},{90,32}},
          lineColor={0,0,0},
          fillColor={255,255,170},
          fillPattern=FillPattern.Backward),
        Rectangle(
          extent={{-90,32},{90,24}},
          lineColor={0,0,0},
          fillColor={95,95,95},
          fillPattern=FillPattern.Backward),
        Rectangle(
          extent={{-90,-24},{90,-32}},
          lineColor={0,0,0},
          fillColor={95,95,95},
          fillPattern=FillPattern.Backward),
        Rectangle(
          extent={{-90,-32},{90,-40}},
          lineColor={0,0,0},
          fillColor={255,255,170},
          fillPattern=FillPattern.Backward)}),                   Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>A <a href=\"modelica://TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface\">GenericPipe_MultiTransferSurface</a> inside two cylindrical walls, one around the other, such as a pipe with cladding or insulation. Both walls conduct heat radially and axially. The notes on <a href=\"modelica://TRANSFORM.Fluid.Pipes.GenericPipe_withWall\">GenericPipe_withWall</a> on the outer heat ports, the start temperatures and the ends hold here too; <code>heatPorts</code> are on the outer face of the second wall.</p>
<h4>Use</h4>
<ul>
<li>Give a thick second wall, such as insulation, several radial nodes: <code>nR_2</code> of <code>Geometry</code>.</li>
<li>The walls touch without resistance where <code>Rc_pps</code> is zero. The change of <code>Rc_pps</code> during a run, <code>dRc_pps</code>, has an effect only if at least one value of <code>Rc_pps</code> is above zero, so give it a small value for a gap that opens later.</li>
<li><code>heatPorts_addWall</code> are on the outer face of the inner wall, inside the contact resistance.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Pipes/GenericPipe_withWallx2.html\">Pipe with walls and insulation</a> (web page).</p>
</html>"));
end GenericPipe_withWallx2;
