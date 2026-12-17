within TRANSFORM.Fluid.Volumes;
model Pressurizer
  "Pressurizer model with separate liquid and vapor states"
  extends TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PartialDrum2Phase(V_total=drumType.V_total_parameter);
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  input SI.Acceleration g_n=systemTF.g_n "Gravitational acceleration, from systemTF unless set here"
    annotation (Dialog(tab="Advanced", group="Inputs"));
  /* General */
  replaceable model DrumType =
    TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.DrumTypes.PartialDrumType
    "Vessel shape, which also sets the total volume"
    annotation(choicesAllMatching=true, Dialog(group="Geometry"));
  DrumType drumType(Vfrac_liquid=Vfrac_liquid,V_liquid=V_liquid,V_vapor=V_vapor) "Vessel level and surface areas";
  /* Constitutive/Closure Models*/
  replaceable model BulkEvaporation =
      TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Evaporation.PartialBulkEvaporation
    "Vapor bubble transport from liquid to vapor phase"
    annotation(choicesAllMatching=true, Dialog(group="Closure Models: 1. Select Model 2. Set parameters"));
  BulkEvaporation bulkEvaporation(x=x_abs_liquid,m=rho_liquid*V_liquid) "Bubbles that leave the liquid region";
  replaceable model BulkCondensation =
      TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.Condensation.PartialBulkCondensation
    "Liquid droplet transport from vapor to liquid phase"
    annotation(choicesAllMatching=true, Dialog(group="Closure Models: 1. Select Model 2. Set parameters"));
  BulkCondensation bulkCondensation(x=x_abs_vapor,m=rho_vapor*V_vapor) "Droplets that leave the vapor region";
  replaceable model MassTransfer_VL =
      TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.PartialPhase_m_flow
    "Vapor-liquid interface mass transport coefficient"
    annotation(choicesAllMatching=true, Dialog(group="Closure Models: 1. Select Model 2. Set parameters"));
  MassTransfer_VL massTransfer_VL(
    redeclare final package Medium = Medium,
    state_liquid=state_liquid,
    state_vapor=state_vapor) "Mass transport at the liquid surface";
  replaceable model HeatTransfer_VL =
      TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.PhaseInterface.PartialPhase_alpha
    "Vapor-liquid interface heat transfer coefficient"
    annotation(choicesAllMatching=true, Dialog(group="Closure Models: 1. Select Model 2. Set parameters"));
  HeatTransfer_VL heatTransfer_VL(
    redeclare final package Medium = Medium,
    state_liquid=state_liquid,
    state_vapor=state_vapor) "Heat transfer at the liquid surface";
  replaceable model HeatTransfer_WL =
      TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.PartialHeatTransfer
    "Wall-liquid heat transfer coefficient"
    annotation(choicesAllMatching=true, Dialog(group="Closure Models: 1. Select Model 2. Set parameters"));
  HeatTransfer_WL heatTransfer_WL(
    redeclare final package Medium = Medium,
    state=state_liquid) "Heat transfer from wall to liquid";
  replaceable model HeatTransfer_WV =
      TRANSFORM.Fluid.Volumes.BaseClasses.BaseDrum.HeatTransfer.PartialHeatTransfer
    "Wall-vapor heat transfer coefficient"
    annotation(choicesAllMatching=true, Dialog(group="Closure Models: 1. Select Model 2. Set parameters"));
  HeatTransfer_WV heatTransfer_WV(
    redeclare final package Medium = Medium,
    state=state_vapor) "Heat transfer from wall to vapor";
  /* Redefiniation of Port Parameters */
  SI.MassFlowRate W_surge "Mass flow rate at surgePort";
  SI.SpecificEnthalpy h_surge "Specific enthalpy of surgePort";
  SI.MassFlowRate W_steam "Mass flow rate at steamPort";
  SI.SpecificEnthalpy h_steam "Specific enthalpy of steamPort";
  SI.MassFlowRate W_spray "Mass flow rate at sprayPort";
  SI.SpecificEnthalpy h_spray "Specific enthalpy of sprayPort";
  /* Constitutive Parameters */
  // Geometry
  SI.Height level = drumType.level "Liquid level above the vessel bottom";
  SI.Area A_surfaceWTotal = drumType.A_surfaceWTotal
    "Total inner wall surface area of pressurizer";
  SI.Area A_surfaceWL = drumType.A_surfaceWL "Wall-Liquid interfacial area";
  SI.Area A_surfaceWV = drumType.A_surfaceWV "Wall-Vapor interfacial area";
  SI.Area A_surfaceVL = drumType.A_surfaceVL "Vapor-Liquid interfacial area";
  // Bulk Behavior
  SI.MassFlowRate W_cBulk "Mass flow rate of bulk condensation";
  SI.MassFlowRate W_eBulk "Mass flow rate of bulk evaporation";
  // Spray
  SI.QualityFactor x_th_spray "Thermodynamic quality of sprayPort";
  SI.MassFlowRate W_cSpray "Mass flow rate of vapor condensed by the spray";
  SI.MassFlowRate W_vapSpray
    "Spray mass flow rate that joins the vapor";
  SI.MassFlowRate W_liqSpray
    "Spray mass flow rate that joins the liquid";
  SI.EnthalpyFlowRate H_cSpray
    "Enthalpy flow rate of vapor condensed by the spray, as it joins the liquid";
  SI.EnthalpyFlowRate H_vapSpray
    "Enthalpy flow rate of spray that joins the vapor";
  SI.EnthalpyFlowRate H_liqSpray
    "Enthalpy flow rate of spray that joins the liquid";
  // Vapor-Liquid Interface
  SI.MassFlowRate W_vl "Mass flow rate from vapor to liquid at the surface";
  SI.Power Q_vl "Heat flow rate from vapor to liquid at the surface";
  // Wall-Liquid/Vapor Interfaces
  SI.Power Q_wl "Heat flow rate from the wall to the liquid";
  SI.Power Q_wv "Heat flow rate from the wall to the vapor";
  /* Additional Parameters */
  SI.QualityFactor x_th_liquid "Thermodynamic quality of liquid region";
  SI.QualityFactor x_abs_liquid "Absolute quality of liquid region";
  SI.QualityFactor x_th_vapor "Thermodynamic quality of vapor region";
  SI.QualityFactor x_abs_vapor "Absolute quality of vapor region";
  Interfaces.FluidPort_State            surgePort(
    p(start=p_start),
    redeclare package Medium = Medium,
    m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0)) "Surge line port at the vessel bottom"
    annotation (Placement(transformation(extent={{-18,-116},{16,-82}},rotation=0)));
  Interfaces.FluidPort_State            sprayPort(
    p(start=p_start),
    redeclare package Medium = Medium,
    m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0)) "Spray port in the vapor region"
    annotation (Placement(transformation(extent={{-77,83},{-43,117}},   rotation=0)));
  Interfaces.FluidPort_State            steamPort(
    p(start=p_start),
    redeclare package Medium = Medium,
    m_flow(max=if allowFlowReversal then +Modelica.Constants.inf else 0)) "Steam port for relief and safety valves"
    annotation (Placement(transformation(extent={{42,82},{78,118}},rotation=0)));
  Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a vaporHeater "Heat port at the vapor temperature"
    annotation (Placement(transformation(extent={{-110,30},{-90,50}})));
  Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a liquidHeater "Heat port for the heaters, at the liquid temperature"
    annotation (Placement(transformation(extent={{-110,-50},{-90,-30}})));
  Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a heatPort_WV "Heat port at the wall in contact with vapor"
    annotation (Placement(transformation(extent={{90,30},{110,50}})));
  Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a heatPort_WL "Heat port at the wall in contact with liquid"
    annotation (Placement(transformation(extent={{90,-50},{110,-30}})));
equation
  assert(abs(V_total - drumType.V_total) < 0.001, "Total volumes don't equate, check that V_total is equal to the volume calculated from the drum type geometry parameters");
  /* Mass Conservation Equations */
  // === Liquid ===
  mb_flow_liquid = W_cBulk - W_eBulk + W_surge + W_liqSpray + W_cSpray + W_vl;
  // === Vapor ===
  mb_flow_vapor = W_eBulk - W_cBulk + W_steam - W_cSpray + W_vapSpray - W_vl;
  /* Energy Conservation Equations */
  // === Liquid ===
  Hb_flow_liquid = W_cBulk*h_fsat
                      - W_eBulk*h_gsat
                      + W_surge*h_surge
                      + H_liqSpray + H_cSpray
                      + W_vl*h_gsat;
  Qb_flow_liquid = liquidHeater.Q_flow + Q_vl + Q_wl;
  Wb_flow_liquid = -p*der(V_liquid);
  // === Vapor ===
  Hb_flow_vapor = W_eBulk*h_gsat
                    - W_cBulk*h_fsat
                    + W_steam*h_steam
                    - W_cSpray*h_vapor + H_vapSpray
                    - W_vl*h_gsat;
  Qb_flow_vapor = vaporHeater.Q_flow - Q_vl + Q_wv;
  Wb_flow_vapor =  -p*der(V_vapor);
  /* Constitutive Models */
  W_eBulk = bulkEvaporation.m_flow;
  W_cBulk = bulkCondensation.m_flow;
  W_vl = massTransfer_VL.alphaD*A_surfaceVL*(T_vapor-T_liquid);
  Q_vl = heatTransfer_VL.alpha*A_surfaceVL*(T_vapor-T_liquid);
  Q_wl = heatTransfer_WL.alpha*A_surfaceWL*(heatPort_WL.T - T_liquid);
  heatPort_WL.Q_flow = Q_wl;
  Q_wv = heatTransfer_WV.alpha*A_surfaceWV*(heatPort_WV.T - T_vapor);
  heatPort_WV.Q_flow = Q_wv;
  // Spray Port physics. Flow into liquid is defined as positive direction.
  // Spray is assumed to reach saturation conditions immediately upon entering
  // which has been shown by experiment to be a reasonable approximation.
   x_th_spray = (h_spray - h_fsat)/(h_gsat-h_fsat);
   if h_spray <= h_fsat then
     W_cSpray = W_spray*(h_fsat-h_spray)/(h_vapor-h_fsat);
     H_cSpray = W_cSpray*h_fsat;
     W_vapSpray = 0;
     H_vapSpray = 0;
     W_liqSpray = W_spray;
     H_liqSpray = W_spray*h_fsat;
   elseif h_spray >= h_gsat then
     W_cSpray = 0;
     H_cSpray = 0;
     W_vapSpray = W_spray;
     H_vapSpray = W_vapSpray*h_spray;
     W_liqSpray = 0;
     H_liqSpray = 0;
   else
     W_cSpray = 0;
     H_cSpray = 0;
     W_vapSpray = W_spray*x_th_spray;
     H_vapSpray = W_vapSpray*h_gsat;
     W_liqSpray = W_spray-W_vapSpray;
     H_liqSpray = W_liqSpray*h_fsat;
   end if;
  /* Additional Parameter Definitions */
  x_th_liquid = (h_liquid - h_fsat)/(h_gsat-h_fsat);
  x_abs_liquid = homotopy(noEvent(if h_liquid <= h_fsat then 0 else x_th_liquid), 0);
  x_th_vapor = (h_vapor - h_fsat)/(h_gsat-h_fsat);
  x_abs_vapor = homotopy(noEvent(if h_vapor >= h_gsat then 1 else x_th_vapor), 1);
  /* Connector Stream Definitions */
  // Surge Port
  surgePort.p = p + rho_liquid*g_n*level;
  surgePort.m_flow = W_surge;
  surgePort.h_outflow = h_liquid;
  h_surge = homotopy(if not allowFlowReversal then inStream(surgePort.h_outflow)
     else noEvent(actualStream(surgePort.h_outflow)), inStream(surgePort.h_outflow));
  // Spray Port
  sprayPort.p = p;
  sprayPort.m_flow = W_spray;
  sprayPort.h_outflow = h_vapor;
  h_spray = homotopy(if not allowFlowReversal then inStream(sprayPort.h_outflow)
     else noEvent(actualStream(sprayPort.h_outflow)), inStream(sprayPort.h_outflow));
  // Steam Port
  steamPort.p = p;
  steamPort.m_flow = W_steam;
  steamPort.h_outflow = h_vapor;
  h_steam = homotopy(if not allowFlowReversal then inStream(steamPort.h_outflow)
     else noEvent(actualStream(steamPort.h_outflow)), inStream(steamPort.h_outflow));
  // Heat Ports
  liquidHeater.T = T_liquid;
  vaporHeater.T = T_vapor;
//   heatPort_WL = T_wl;
//   heatPort_WV = T_vl;
  annotation (defaultComponentName="drum2Phase",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
         graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={28,108,200},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-99,1},{99,-99}},
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None),
        Ellipse(
          extent={{-66,46},{-60,38}},
          pattern=LinePattern.None,
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-82,72},{-76,64}},
          pattern=LinePattern.None,
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-16,54},{-10,46}},
          pattern=LinePattern.None,
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-28,84},{-22,76}},
          pattern=LinePattern.None,
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{20,36},{26,28}},
          pattern=LinePattern.None,
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-38,28},{-32,20}},
          pattern=LinePattern.None,
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{64,66},{70,58}},
          pattern=LinePattern.None,
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{24,74},{30,66}},
          pattern=LinePattern.None,
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{66,34},{72,26}},
          pattern=LinePattern.None,
          fillColor={170,213,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-72,-16},{-66,-24}},
          pattern=LinePattern.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-36,-40},{-30,-48}},
          pattern=LinePattern.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-72,-44},{-66,-52}},
          pattern=LinePattern.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Ellipse(
          extent={{14,-32},{20,-40}},
          pattern=LinePattern.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Ellipse(
          extent={{64,-48},{70,-56}},
          pattern=LinePattern.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Ellipse(
          extent={{48,-12},{54,-20}},
          pattern=LinePattern.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Ellipse(
          extent={{32,-64},{38,-72}},
          pattern=LinePattern.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-12,-14},{-6,-22}},
          pattern=LinePattern.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-52,-68},{-46,-76}},
          pattern=LinePattern.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0})}),
    Documentation(info="<html>
<p>Pressurizer with a liquid and a vapor region that share one pressure but not one temperature, so it can follow a fast insurge or outsurge. <code>Pressurizer_Simple</code> keeps both phases saturated, and <code>Pressurizer_withWall</code> adds the heat capacity of the wall.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Spray reaches saturation as it enters: there is no delay for the fall of the droplets. Subcooled spray takes the heat for this from vapor, which condenses and joins the liquid with it.</li>
<li>The medium has to be without species or trace substances, as the model has no balance for them.</li>
</ul>
<h4>Use</h4>
<ul>
<li>The closure models with a constant coefficient exchange nothing until that coefficient is given a value.</li>
<li>Connect <code>heatPort_WL</code> and <code>heatPort_WV</code> when their heat transfer coefficient is zero. Left open, the wall temperature there is undetermined and the run fails.</li>
</ul>
</html>",
        revisions="<htm_liquid>
<ul>
<li><i>30 May 2005</i>
    by <a href=\"mailto:francesco.casella@polimi.it\">Francesco Casella</a>:<br>
       Initialisation support added.</li>
<li><i>16 Dec 2004</i>
    by <a href=\"mailto:francesco.casella@polimi.it\">Francesco Casella</a>:<br>
       Standard medium definition added.</li>
<li><i>5 Jul 2004</i>
    by <a href=\"mailto:francesco.casella@polimi.it\">Francesco Casella</a>:<br>
       Adapted to Modelica.Media.</li>
<li><i>1 Feb 2004</i>
    by <a href=\"mailto:francesco.casella@polimi.it\">Francesco Casella</a>:<br>
       Improved equations for drum geometry.</li>
<li><i>1 Oct 2003</i>
    by <a href=\"mailto:francesco.casella@polimi.it\">Francesco Casella</a>:<br>
       First release.</li>
</ul>
"), Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}})));
end Pressurizer;
