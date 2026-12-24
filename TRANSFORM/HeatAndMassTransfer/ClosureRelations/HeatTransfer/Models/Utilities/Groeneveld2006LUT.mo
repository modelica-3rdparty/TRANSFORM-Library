within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Utilities;
model Groeneveld2006LUT "Critical heat flux model from the 2006 look-up table"
  extends Modelica.Blocks.Interfaces.SO;
  parameter Boolean[8] use_Ks=fill(false, 8)
    "= true to apply the correction factor, one element for each of K1 to K8"
    annotation (Evaluate=true);
  input SI.Length D_hyd=1.0
    "Hydraulic diameter of subchannel. Used in K = 1,3,4,7" annotation (Dialog(
        group="Inputs", enable=if use_Ks[1] or use_Ks[3] or use_Ks[4] or use_Ks[7]
           then true else false));
  input SI.Length D_htr=1.0 "Heater element diameter. Used in K = 2"
    annotation (Dialog(group="Inputs", enable=use_Ks[2]));
  input SI.Length Pitch=1.0
    "Center distance between heating elements. Used in K = 2"
    annotation (Dialog(group="Inputs", enable=use_Ks[2]));
  input SItf.NonDim K_g=1.0
    "Pressure loss coefficient of spacer. Used in K = 3"
    annotation (Dialog(group="Inputs", enable=use_Ks[3]));
  input SI.Length L_sp=1.0
    "Distance to the mid-plane of the spacer upstream. Used in K = 3"
    annotation (Dialog(group="Inputs", enable=use_Ks[3]));
  input SI.Length L_htd=1.0 "Heated length. Used in K = 4"
    annotation (Dialog(group="Inputs", enable=use_Ks[4]));
  input SI.Density rho_lsat=1.0 "Fluid saturation density. Used in K = 4,7,8"
    annotation (Dialog(group="Inputs", enable=if use_Ks[4] or use_Ks[7] or use_Ks[
          8] then true else false));
  input SI.Density rho_vsat=1.0 "Vapor saturation density. Used in K = 4,7,8"
    annotation (Dialog(group="Inputs", enable=if use_Ks[4] or use_Ks[7] or use_Ks[
          8] then true else false));
  input SI.HeatFlux q_BLA=1.0 "Boiling length average heat flux. Used in K = 5"
    annotation (Dialog(group="Inputs", enable=use_Ks[5]));
  input SI.HeatFlux q_local=1.0 "Local heat flux. Used in K = 5"
    annotation (Dialog(group="Inputs", enable=use_Ks[5]));
  input SI.HeatFlux q_rc_avg=1.0
    "Average R/C flux at a height z. Used in K = 6"
    annotation (Dialog(group="Inputs", enable=use_Ks[6]));
  input SI.HeatFlux q_rc_max=1.0
    "Maximum R/C flux at a height z. Used in K = 6"
    annotation (Dialog(group="Inputs", enable=use_Ks[6]));
  input SItf.NonDim f_L=1.0 "Friction factor of the channel. Used in K = 7"
    annotation (Dialog(group="Inputs", enable=use_Ks[7]));
  input SI.Acceleration g_n=Modelica.Constants.g_n
    "Gravity coefficient. Used in K = 7"
    annotation (Dialog(group="Inputs", enable=use_Ks[7]));
  // Set by input connectors
  //   input SIadd.NonDim x_abs=noEvent(max(0.0, min(1.0, x_th))) "Absolute quality. Used in table interpolation and  K = 2,4,5,6,7,8" annotation (
  //       Dialog(group="Inputs", enable=if use_Ks[2] or use_Ks[4] or use_Ks[5] or
  //           use_Ks[6] or use_Ks[7] or use_Ks[8] then true else false));
  //   input SIadd.MassFlux G=1.0 "Mass flux. Used in table interpolation and K = 3,7,8" annotation (Dialog(group="Inputs",
  //         enable=if use_Ks[3] or use_Ks[7] or use_Ks[8] then true else false));
  Modelica.Blocks.Interfaces.RealInput P(unit="Pa")
    "Pressure. Used in table interpolation" annotation (Placement(
        transformation(extent={{-140,20},{-100,60}}), iconTransformation(extent=
           {{-140,20},{-100,60}})));
  Modelica.Blocks.Interfaces.RealInput x_th(unit="1")
    "Thermodynamic quality. Used in table interpolation and in calculation of x_abs for K = 2,4,5,6,7,8"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Modelica.Blocks.Interfaces.RealInput G(unit="kg/(m2.s)")
    "Mass flux, negative for downward flow. Used in table interpolation and K = 3,7,8" annotation (
      Placement(transformation(extent={{-140,-60},{-100,-20}}),
        iconTransformation(extent={{-140,-60},{-100,-20}})));
  SItf.NonDim x_abs=noEvent(max(0.0, min(1.0, x_th)))
    "Absolute quality. Used in table interpolation and K = 2,4,5,6,7,8";
  SDF.NDTable q(
    nin=3,
    readFromFile=true,
    dataUnit="W/m2",
    scaleUnits={"kg/(m2.s)","1","Pa"},
    interpMethod=SDF.Types.InterpolationMethod.Akima,
    extrapMethod=SDF.Types.ExtrapolationMethod.Linear,
    dataset="/q",
    filename=Modelica.Utilities.Files.loadResource("modelica://TRANSFORM/Resources/data/chf/2006LUT.sdf"))
    "Critical heat flux of the table"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Real[8] Ks "Correction factors. Ks[8] is the factor on the pool boiling value, not on that of the table";
  SI.HeatFlux q_lowFlow "Critical heat flux with factor 8, before the factors 1 to 7";
  Modelica.Blocks.Math.Abs absG
    annotation (Placement(transformation(extent={{-60,-50},{-40,-30}})));
protected
  SDF.NDTable q_pool(
    nin=3,
    readFromFile=true,
    dataUnit="W/m2",
    scaleUnits={"kg/(m2.s)","1","Pa"},
    interpMethod=SDF.Types.InterpolationMethod.Akima,
    extrapMethod=SDF.Types.ExtrapolationMethod.Linear,
    dataset="/q",
    filename=Modelica.Utilities.Files.loadResource("modelica://TRANSFORM/Resources/data/chf/2006LUT.sdf")) if use_Ks[8]
    "Critical heat flux of the table for pool boiling: no flow, quality 0"
    annotation (Placement(transformation(extent={{-10,50},{10,70}})));
  Modelica.Blocks.Sources.Constant zero(k=0) if use_Ks[8]
    annotation (Placement(transformation(extent={{-60,70},{-40,90}})));
  constant SItf.MassFlux G_low=400 "Downward mass flux below which factor 8 acts";
  Modelica.Blocks.Interfaces.RealInput q_pool_y(unit="W/m2") "Value of q_pool, 0 without factor 8";
equation
  Ks[1] = if not use_Ks[1] then 1.0 else
    Internal.GroeneveldCorrectionFactors.K_1(D_hyd);
  Ks[2] = if not use_Ks[2] then 1.0 else
    Internal.GroeneveldCorrectionFactors.K_2(
    D_htr,
    Pitch,
    x_abs);
  Ks[3] = if not use_Ks[3] then 1.0 else
    Internal.GroeneveldCorrectionFactors.K_3(
    D_hyd,
    G,
    K_g,
    L_sp);
  Ks[4] = if use_Ks[3] or not use_Ks[4] then 1.0 else
    Internal.GroeneveldCorrectionFactors.K_4(
    D_hyd,
    L_htd,
    rho_lsat,
    rho_vsat,
    x_abs);
  Ks[5] = if not use_Ks[5] then 1.0 else
    Internal.GroeneveldCorrectionFactors.K_5(
    q_BLA,
    q_local,
    x_abs);
  Ks[6] = if not use_Ks[6] then 1.0 else
    Internal.GroeneveldCorrectionFactors.K_6(
    q_rc_avg,
    q_rc_max,
    x_abs);
  Ks[7] = if not use_Ks[7] then 1.0 else
    Internal.GroeneveldCorrectionFactors.K_7(
    D_hyd,
    f_L,
    G,
    rho_lsat,
    rho_vsat,
    x_abs,
    g_n);
  Ks[8] = if not use_Ks[8] then 1.0 else
    Internal.GroeneveldCorrectionFactors.K_8(
    G,
    rho_lsat,
    rho_vsat,
    x_abs);
  // The heat flux is interpolated, not a factor on the table: the table is 0 at a quality of 1
  q_lowFlow = if not use_Ks[8] then q.y else
    noEvent(if G > -G_low and G < 0 and x_th >= 0 then (-G*q.y + (G_low + G)*q_pool_y*Ks[8])/G_low else q.y);
  if not use_Ks[8] then
    q_pool_y = 0;
  end if;
  y = q_lowFlow*Ks[1]*Ks[2]*Ks[3]*Ks[4]*Ks[5]*Ks[6]*Ks[7];
  connect(q_pool.y, q_pool_y);
  connect(zero.y, q_pool.u[1]) annotation (Line(points={{-39,80},{-20,80},{-20,58.6667},{-12,58.6667}}, color={0,0,127}));
  connect(zero.y, q_pool.u[2]) annotation (Line(points={{-39,80},{-20,80},{-20,60},{-12,60}}, color={0,0,127}));
  connect(P, q_pool.u[3]) annotation (Line(points={{-120,40},{-30,40},{-30,61.3333},{-12,61.3333}}, color={0,0,127}));
  connect(x_th, q.u[2]) annotation (Line(points={{-120,0},{-12,0}}, color={0,0,127}));
  connect(P, q.u[3]) annotation (Line(points={{-120,40},{-30,40},{-30,1.33333},{
          -12,1.33333}}, color={0,0,127}));
  connect(G, absG.u)
    annotation (Line(points={{-120,-40},{-62,-40}}, color={0,0,127}));
  connect(absG.y, q.u[1]) annotation (Line(points={{-39,-40},{-30,-40},{-30,
          -1.33333},{-12,-1.33333}}, color={0,0,127}));
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Bitmap(extent={{-98,-98},{98,98}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/CHF.jpg"),
        Text(
          extent={{34,-70},{112,-100}},
          textColor={0,0,0},
          textString="*Ks"),
        Text(
          extent={{-96,54},{-74,26}},
          textColor={0,0,0},
          textString="P"),
        Text(
          extent={{-96,14},{-74,-14}},
          textColor={0,0,0},
          textString="x"),
        Text(
          extent={{-96,-26},{-74,-54}},
          textColor={0,0,0},
          textString="G")}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Critical heat flux of water from the 2006 look-up table [Groeneveld2007], with the correction factors turned on in <code>use_Ks</code> [IAEA-TECDOC-1203, Table 3.3]:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Element</th><th>Corrects for</th></tr>
<tr><td>1</td><td>Diameter</td></tr>
<tr><td>2</td><td>Bundle geometry</td></tr>
<tr><td>3</td><td>Spacers</td></tr>
<tr><td>4</td><td>Heated length</td></tr>
<tr><td>5</td><td>Axial heat flux distribution</td></tr>
<tr><td>6</td><td>Radial and circumferential heat flux distribution</td></tr>
<tr><td>7</td><td>Flow orientation</td></tr>
<tr><td>8</td><td>Low flow downward</td></tr>
</table>
<h4>Equations</h4>
<p>The factors 1 to 7 multiply the value of the table at the mass flux <code>abs(G)</code>. Factor 8 changes this value for <code>-400 &lt; G &lt; 0</code>, in kg/(m2.s), and <code>x_th &gt;= 0</code>. It is then interpolated to the critical heat flux of pool boiling, which is the table at no flow and a quality of 0, times <code>K_8</code>:</p>
<pre>q = abs(G)/400*q_table(abs(G), x_th, P) + (1 - abs(G)/400)*q_table(0, 0, P)*K_8</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>Without correction factors the value is for a vertical tube of 8 mm diameter: all factors are off by default.</li>
<li>Element 4 has no effect when element 3 is on, because the spacer factor includes the effect of the heated length.</li>
<li>Element 8 acts only on downward flow of less than 400 kg/(m2.s), which needs a negative <code>G</code>.</li>
<li>With element 8 on, the critical heat flux has steps: at a quality of 0, because the source leaves the table unchanged for subcooled water but does not say where that begins (24 % at 7 MPa and -100 kg/(m2.s)), and where the flow turns from downward to upward.</li>
<li>The table covers 0.1 to 21 MPa, 0 to 8000 kg/(m2.s) and thermodynamic qualities of -0.5 to 1. Outside, it is extrapolated linearly.</li>
</ul>
<h4>References</h4>
<p>[IAEA-TECDOC-1203] International Atomic Energy Agency. <i>Thermohydraulic Relationships for Advanced Water Cooled Reactors</i>. IAEA-TECDOC-1203, 2001. https://www-pub.iaea.org/MTCD/publications/PDF/te_1203_prn.pdf</p>
<p>[Groeneveld2007] Groeneveld, D. C. et al. <i>The 2006 CHF look-up table</i>. Nuclear Engineering and Design 237, 1909-1922, 2007. https://doi.org/10.1016/j.nucengdes.2007.02.014</p>
</html>"));
end Groeneveld2006LUT;
