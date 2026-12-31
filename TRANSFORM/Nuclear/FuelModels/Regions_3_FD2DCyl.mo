within TRANSFORM.Nuclear.FuelModels;
model Regions_3_FD2DCyl
  "2-D finite difference fuel pin model with three regions"
  parameter Real nParallel=1 "# of parallel pins";
  replaceable package Material_1 =
      TRANSFORM.Media.Interfaces.Solids.PartialAlloy
                                              "Region 1 material"
  annotation (choicesAllMatching=true);
  replaceable package Material_2 =
      TRANSFORM.Media.Interfaces.Solids.PartialAlloy
                                              "Region 2 material"
  annotation (choicesAllMatching=true);
  replaceable package Material_3 =
      TRANSFORM.Media.Interfaces.Solids.PartialAlloy
                                              "Region 3 material"
  annotation (choicesAllMatching=true);
  parameter Integer nZ=4 "# of discrete axial volumes";
  parameter Integer nR_1=3 "# of radial nodes in region 1";
  parameter Integer nR_2=3 "# of radial nodes in region 2";
  parameter Integer nR_3=3 "# of radial nodes in region 3";
  input SI.Length length "Heated length of the pin"
    annotation (Dialog(group="Inputs"));
  input SI.Length zs[nZ]=linspace(
      0.5*length/nZ,
      length*(1 - 0.5/nZ),
      nZ) "Axial node positions" annotation (Dialog(group="Inputs"));
  input SI.Length r_1_inner = 0 "Inner radius of region 1"
    annotation (Dialog(group="Inputs"));
  input SI.Length r_1_outer = 0.01 "Outer radius of region 1"
    annotation (Dialog(group="Inputs"));
  input SI.Length r_2_outer = r_1_outer + 0.001 "Outer radius of region 2"
    annotation (Dialog(group="Inputs"));
  input SI.Length r_3_outer = r_2_outer + 0.001 "Outer radius of region 3"
    annotation (Dialog(group="Inputs"));
  input SI.Length rs_1[nR_1]=linspace(
      r_1_inner,
      r_1_outer,
      nR_1) "Radial node positions in region 1"
    annotation (Dialog(group="Inputs"));
  input SI.Length rs_2[nR_2]=linspace(
      r_1_outer,
      r_2_outer,
      nR_2) "Radial node positions in region 2"
    annotation (Dialog(group="Inputs"));
  input SI.Length rs_3[nR_3]=linspace(
      r_2_outer,
      r_3_outer,
      nR_3) "Radial node positions in region 3"
    annotation (Dialog(group="Inputs"));
  /* Assumptions */
  parameter Modelica.Fluid.Types.Dynamics energyDynamics=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial
    "Formulation of energy balances" annotation(Dialog(tab="Advanced",group="Dynamics"));
  /* Initialization */
  parameter SI.Temperature T_start_1=Material_1.T_default "Start temperature of region 1"
    annotation (Dialog(tab="Initialization"));
  parameter SI.Temperature T_start_2=Material_2.T_default "Start temperature of region 2"
    annotation (Dialog(tab="Initialization"));
  parameter SI.Temperature T_start_3=Material_3.T_default "Start temperature of region 3"
    annotation (Dialog(tab="Initialization"));
  parameter SI.Temperature Ts_start_1[nR_1,nZ]=fill(
      T_start_1,
      nR_1,
      nZ) "Start temperature of each node of region 1" annotation (Dialog(tab="Initialization"));
  parameter SI.Temperature Ts_start_2[nR_2,nZ]=[{Ts_start_1[end, :]};
      fill(
      T_start_2,
      nR_2 - 1,
      nZ)] "Start temperature of each node of region 2" annotation (Dialog(tab="Initialization"));
  parameter SI.Temperature Ts_start_3[nR_3,nZ]=[{Ts_start_2[end, :]};
      fill(
      T_start_3,
      nR_3 - 1,
      nZ)] "Start temperature of each node of region 3" annotation (Dialog(tab="Initialization"));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Cylinder_FD
    region_1(
    use_q_ppp=true,
    Tref(displayUnit="K") = T_start_1,
    length=length,
    nR=nR_1,
    nZ=nZ,
    redeclare package Material = Material_1,
    energyDynamics=energyDynamics,
    r_inner=r_1_inner,
    r_outer=r_1_outer,
    rs=rs_1,
    zs=zs,
    Ts_start=Ts_start_1,
    redeclare model SolutionMethod_FD =
        HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Cylindrical.SolutionMethods.AxVolCentered_2D) "Conduction in region 1, heated"
    annotation (Placement(transformation(extent={{-53,-17},{-21,17}})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.BoundaryConditions.Adiabatic_FD
    adiabatic_FD(nNodes=region_1.nR) "Adiabatic top of region 1" annotation (Placement(transformation(
        extent={{-5,-4},{5,4}},
        rotation=-90,
        origin={-37,22})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.BoundaryConditions.Adiabatic_FD
    adiabatic_FD1(nNodes=region_1.nR) "Adiabatic bottom of region 1" annotation (Placement(transformation(
        extent={{-5,-4},{5,4}},
        rotation=90,
        origin={-37,-22})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.BoundaryConditions.Adiabatic_FD
    adiabatic_FD6(nNodes=region_1.nZ) "Adiabatic inner surface of region 1"
    annotation (Placement(transformation(extent={{-62,-4},{-52,4}})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Interfaces.AxPowTOAxVolHeat
    PtoQConv(
    r_inner=region_1.r_inner,
    r_outer=region_1.r_outer,
    length=region_1.length,
    nR=region_1.nR,
    nZ=region_1.nZ,
    nParallel=nParallel) "Power of each axial volume to volumetric heat" annotation (Placement(transformation(
        extent={{-15,-13},{15,13}},
        rotation=0,
        origin={-73,30})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Interfaces.ScalePower
    scalePower(nNodes=region_1.nZ, nParallel=nParallel) "Heat flow of one pin to all parallel pins"
    annotation (Placement(transformation(extent={{60,-7},{80,7}})));
  Modelica.Blocks.Interfaces.RealInput           Power_in[size(PtoQConv.Power_in,
    1)] "Power of each axial volume, all parallel pins together" annotation (
      Placement(transformation(extent={{-140,10},{-100,50}}),
        iconTransformation(extent={{-120,-10},{-100,10}})));
  Modelica.Fluid.Interfaces.HeatPorts_b heatPorts_b[region_1.nZ] "Heat ports at the outer surface, all parallel pins together"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=-90,
        origin={100,0}), iconTransformation(
        extent={{-35,-10},{35,10}},
        rotation=-90,
        origin={102,1})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.BoundaryConditions.Adiabatic_FD
    adiabatic_FD2(nNodes=region_2.nR) "Adiabatic top of region 2"
                                     annotation (Placement(transformation(
        extent={{-5,-4},{5,4}},
        rotation=-90,
        origin={-1,22})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Cylinder_FD
    region_2(
    length=length,
    nZ=nZ,
    energyDynamics=energyDynamics,
    zs=zs,
    nR=nR_2,
    r_inner=r_1_outer,
    r_outer=r_2_outer,
    rs=rs_2,
    Tref(displayUnit="K") = T_start_2,
    Ts_start=Ts_start_2,
    redeclare model SolutionMethod_FD =
        HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Cylindrical.SolutionMethods.AxVolCentered_2D,
    use_q_ppp=false,
    redeclare package Material = Material_2) "Conduction in region 2"
    annotation (Placement(transformation(extent={{-17,-17},{15,17}})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.BoundaryConditions.Adiabatic_FD
    adiabatic_FD3(nNodes=region_2.nR) "Adiabatic bottom of region 2" annotation (Placement(transformation(
        extent={{-5,-4},{5,4}},
        rotation=90,
        origin={-1,-22})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.BoundaryConditions.Adiabatic_FD
    adiabatic_FD4(nNodes=region_3.nR) "Adiabatic top of region 3"
                                     annotation (Placement(transformation(
        extent={{-5,-4},{5,4}},
        rotation=-90,
        origin={33,22})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Cylinder_FD
    region_3(
    length=length,
    nZ=nZ,
    energyDynamics=energyDynamics,
    zs=zs,
    redeclare model SolutionMethod_FD =
        HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.Cylindrical.SolutionMethods.AxVolCentered_2D,
    use_q_ppp=false,
    nR=nR_3,
    r_inner=r_2_outer,
    r_outer=r_3_outer,
    rs=rs_3,
    Tref(displayUnit="K") = T_start_3,
    Ts_start=Ts_start_3,
    redeclare package Material = Material_3) "Conduction in region 3"
    annotation (Placement(transformation(extent={{17,-17},{49,17}})));
  TRANSFORM.HeatAndMassTransfer.DiscretizedModels.ClassicalMethod.BoundaryConditions.Adiabatic_FD
    adiabatic_FD5(nNodes=region_3.nR) "Adiabatic bottom of region 3" annotation (Placement(transformation(
        extent={{-5,-4},{5,4}},
        rotation=90,
        origin={33,-22})));
  SI.Length dzs[nZ]={if i == 1 then 2*zs[i] else 2*(zs[i] - zs[i - 1]) - dzs[i - 1] for i in 1:nZ}
    "Height of each axial volume, as in region_1";
equation
  // PtoQConv spreads each power over the height length/nZ: scale it to the height of the volume
  PtoQConv.Power_in = {Power_in[i]*length/(nZ*dzs[i]) for i in 1:nZ};
  connect(adiabatic_FD6.port, region_1.heatPorts_inner)
    annotation (Line(points={{-52,0},{-46.44,0}}, color={191,0,0}));
  connect(adiabatic_FD.port, region_1.heatPorts_top)
    annotation (Line(points={{-37,17},{-37,10.37}}, color={191,0,0}));
  connect(adiabatic_FD1.port, region_1.heatPorts_bottom)
    annotation (Line(points={{-37,-17},{-37,-10.03}}, color={191,0,0}));
  connect(PtoQConv.q_ppp, region_1.q_ppp_input)
    annotation (Line(points={{-56.5,30},{-43.4,6.8}}, color={0,0,127}));
  connect(scalePower.heatPorts_b, heatPorts_b)
    annotation (Line(points={{80,8.88178e-016},{90,8.88178e-016},{90,0},{100,0}},
                                              color={127,0,0}));
  connect(adiabatic_FD2.port, region_2.heatPorts_top)
    annotation (Line(points={{-1,17},{-1,14.5},{-1,10.37}}, color={191,0,0}));
  connect(adiabatic_FD3.port, region_2.heatPorts_bottom) annotation (Line(
        points={{-1,-17},{-1,-13.5},{-1,-10.03}}, color={191,0,0}));
  connect(region_1.heatPorts_outer, region_2.heatPorts_inner)
    annotation (Line(points={{-27.56,0},{-10.44,0}}, color={127,0,0}));
  connect(region_2.heatPorts_outer, region_3.heatPorts_inner)
    annotation (Line(points={{8.44,0},{23.56,0}}, color={127,0,0}));
  connect(region_3.heatPorts_outer, scalePower.heatPorts_a)
    annotation (Line(points={{42.44,0},{51.22,0},{60,0}}, color={127,0,0}));
  connect(adiabatic_FD5.port, region_3.heatPorts_bottom) annotation (Line(
        points={{33,-17},{33,-14.5},{33,-10.03}}, color={191,0,0}));
  connect(adiabatic_FD4.port, region_3.heatPorts_top)
    annotation (Line(points={{33,17},{33,13.5},{33,10.37}}, color={191,0,0}));
  annotation (defaultComponentName="fuelModel",
      Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}})), Icon(coordinateSystem(preserveAspectRatio=false,
          extent={{-100,-100},{100,100}}), graphics={
        Text(
          extent={{-149,142},{151,102}},
          textColor={0,0,255},
          textString="%name"),
        Ellipse(
          extent={{-100,100},{100,-100}},
          fillPattern=FillPattern.Solid,
          fillColor={135,135,135},
          pattern=LinePattern.None),
        Ellipse(
          extent={{-90,90},{90,-90}},
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{-81,80},{81,-80}},
          fillColor={255,128,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None)}),
    Documentation(info="<html>
<p>Temperatures along the radius and the length of a cylindrical rod of fuel (region 1), gap (region 2) and cladding (region 3). The heat is made in the fuel only and leaves through the outer surface. The gap is a solid layer of constant size that only conducts, so give it a material with the effective conductivity of the gap.</p>
<h4>Use</h4>
<ul>
<li><code>Power_in</code> is the power in W of each axial volume of all <code>nParallel</code> rods together; so is the heat flow at <code>heatPorts_b</code>.</li>
<li>The average fuel temperature needs more nodes than the default of 3. In steady solid fuel of constant conductivity its rise above the surface is too low by 12.5 % with 3 nodes and by 1 % with 8.</li>
</ul>
<p>For hollow fuel, volumes of unequal height, start values and the border between two regions, see <a href=\"modelica://TRANSFORM.Nuclear.FuelModels\">FuelModels</a>.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/FuelModels/Regions_3_FD2DCyl.html\">Fuel rod with one to three layers</a> (web page).</p>
</html>"));
end Regions_3_FD2DCyl;
