within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models;
partial model PartialHeatTransfer
  "Base heat transfer model"
  replaceable package Medium = Modelica.Media.Air.MoistAir constrainedby Modelica.Media.Interfaces.PartialMedium
                                            "Medium in the component"
    annotation (choicesAllMatching=true, Dialog(tab="Internal Interface"));
  parameter Integer nHT=1 "# of heat transfer segments"
    annotation (Dialog(tab="Internal Interface"));
  parameter Integer flagIdeal = 0 "= 1 if the wall is at the fluid state, else 0" annotation (Dialog(tab="Internal Interface"));
  input Medium.ThermodynamicState states[nHT] "Thermodynamic state of fluid"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Temperature Ts_wall[nHT] "Wall temperature"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Temperature Ts_fluid[nHT] "Fluid temperature"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Velocity vs[nHT] "Fluid velocity"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Diameter dimensions[nHT]
    "Characteristic dimension (e.g. hydraulic diameter)"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Area crossAreas[nHT] "Cross sectional flow area"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Length dlengths[nHT]
    "Flow length of each segment"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Height roughnesses[nHT] "Average height of surface asperities"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
   parameter SI.ReynoldsNumber Re_lam(max=Re_turb) = 2300
     "Laminar transition Reynolds number, for models with a transition" annotation (Dialog(tab="Advanced"));
   parameter SI.ReynoldsNumber Re_turb(min=Re_lam) = 4000
     "Turbulent transition Reynolds number, for models with a transition" annotation (Dialog(tab="Advanced"));
  SI.Temperature Ts_film[nHT]=0.5*(Ts_wall + Ts_fluid) "Film temperature";
  Medium.ThermodynamicState states_film[nHT]=states_film_default
    "Film state, by default with the pressure and composition of the fluid";
  SI.MassFlowRate m_flows[nHT] "Fluid mass flow rate";
  SI.Velocity vs_film[nHT]
    "Velocity with properties evaluated at film temperature";
  SI.ReynoldsNumber Res[nHT] "Reynolds number";
  SI.ReynoldsNumber Res_film[nHT]
    "Reynolds number with properties evaluated at film temperature";
  SI.PrandtlNumber Prs[nHT] "Prandtl number";
  SI.PrandtlNumber Prs_film[nHT]
    "Prandtl number with properties evaluated at film temperature";
  SI.Length xs[nHT] "Distance of each segment center from the flow inlet";
  SI.CoefficientOfHeatTransfer alphas[nHT] "Coefficient of heat transfer";
  SI.NusseltNumber Nus[nHT] "Nusselt number";
protected
  function filmTemperature "Film temperature, kept on the fluid's side of a change of phase"
    extends TRANSFORM.Icons.Function;
    input Medium.ThermodynamicState state "State of the fluid";
    input SI.Temperature T_fluid "Fluid temperature";
    input SI.Temperature T_mean "Mean of wall and fluid temperature";
    input SI.MassFraction X[:] "Composition";
    input Real x_film "Quality from which a mixture of liquid and vapor counts as vapor";
    output SI.Temperature T_film "Film temperature";
  protected
    // A state from the enthalpy could come closer, but its integer phase then becomes an unknown in the loop of a wall temperature, which OpenModelica
    // does not compile for Alphas_TwoPhase_5Region
    constant SI.TemperatureDifference dT=1.05 "Largest distance of the film to saturation past it. Some media give no state for a pressure and a temperature within 1 K of it";
    SI.Pressure p=Medium.pressure(state);
    SI.Temperature T_a=Medium.temperature(state) "Temperature on the fluid's side";
    SI.Temperature T_b=T_mean "Temperature on the wall's side";
    SI.Temperature T_m;
    SI.Temperature T_f "Film temperature before the shift at the boundary of the water tables";
    SI.SpecificEnthalpy h=Medium.specificEnthalpy(state);
    SI.SpecificEnthalpy h_a=h;
    SI.SpecificEnthalpy h_b;
    SI.SpecificEnthalpy h_m;
    Real r "Density on the wall's side over density of the fluid";
    Medium.ThermodynamicState state_a;
    Medium.ThermodynamicState state_b;
    SI.TemperatureDifference d "Distance of the film to saturation";
    SI.Temperature T_lim "Film temperature with the full limit";
    SI.Temperature T_fade "Film temperature with the limit faded out";
    Real w "Weight of the limit: 1 for a density ratio of liquid to vapor of 2.4 or more, 0 for 2.2 or less";
    Integer n=0;
  algorithm
    T_f := T_mean;
    r := Medium.density(Medium.setState_pTX(p, TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(p, T_b, Medium.mediumName == "R134a_ph"), X))/Medium.density(state);
    // Without a change of phase the density itself (liquids) or density times temperature (gases) changes little
    if (r < 0.7 or r > 1.4) and (r*T_b/T_fluid < 0.7 or r*T_b/T_fluid > 1.4) then
      // Look for enthalpies between fluid and wall with nearly the same temperature: a mixture at saturation. Without it, there is no change of phase
      h_b := Medium.specificEnthalpy(Medium.setState_pTX(p, TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(p, T_b, Medium.mediumName == "R134a_ph"), X));
      while (abs(T_b - T_a) > 1e-7*abs(h_b - h_a) or n < 1) and n < 15 loop
        n := n + 1;
        h_m := 0.5*(h_a + h_b);
        T_m := Medium.temperature(Medium.setState_phX(p, h_m, X));
        if abs(T_m - T_a) < abs(T_b - T_m) then
          h_b := h_m;
          T_b := T_m;
        else
          h_a := h_m;
          T_a := T_m;
        end if;
      end while;
      if abs(T_b - T_a) <= 1e-7*abs(h_b - h_a) then
        state_a := Medium.setState_pTX(p, TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(p, T_a - dT, Medium.mediumName == "R134a_ph"), X);
        state_b := Medium.setState_pTX(p, TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(p, T_a + dT, Medium.mediumName == "R134a_ph"), X);
        h_a := Medium.specificEnthalpy(state_a);
        h_b := Medium.specificEnthalpy(state_b);
        // The media give slightly different temperatures over the mixture: take the middle, whatever the enthalpy found
        T_a := Medium.temperature(Medium.setState_phX(p, 0.5*(h_a + h_b), X));
        // Past saturation the film goes back on the fluid's side as far as the mean is on the other side: no step, and no state closer to
        // saturation than the mean itself. At least 0.1 K, because the media are not exact to a few hundredths of a kelvin there
        d := min(dT, max(0.1, abs(T_mean - T_a)));
        T_lim := if h - h_a < x_film*(h_b - h_a) then min(T_mean, T_a - d) else max(T_mean, T_a + d);
        // Towards the critical pressure liquid and vapor become alike and the mixture is hard to find: the limit fades out
        w := max(0, min(1, 5*(Medium.density(state_a)/Medium.density(state_b) - 2.2)));
        // Three variables: OpenModelica 1.27 differentiates y := f(y) with the new y
        T_fade := T_mean + w^2*(3 - 2*w)*(T_lim - T_mean);
        T_f := if T_fade < T_a then min(T_fade, T_a - d) else max(T_fade, T_a + d);
      end if;
    end if;
    T_film := TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(p, T_f, Medium.mediumName == "R134a_ph");
    annotation (Inline=false, LateInline=false);
  end filmTemperature;
  Real x_film[nHT]=fill(0.5, nHT)
    "Quality from which a mixture of liquid and vapor has a film of vapor";
  Medium.ThermodynamicState states_film_default[nHT]
    "State at the film temperature, with the pressure and composition of the fluid";
  final parameter SI.ReynoldsNumber Re_center=0.5*(Re_lam + Re_turb)
    "Re smoothing transition center";
  final parameter SI.ReynoldsNumber Re_width=Re_turb - Re_center
    "Re smoothing transition width";
equation
  for i in 1:nHT loop
    // A medium of fixed composition (nXi = 0) need not have the function massFraction
    if Medium.nXi == 0 then
      states_film_default[i] = Medium.setState_pTX(
        Medium.pressure(states[i]),
        filmTemperature(
          states[i],
          Ts_fluid[i],
          Ts_film[i],
          Medium.X_default,
          x_film[i]),
        Medium.X_default);
    else
      states_film_default[i] = Medium.setState_pTX(
        Medium.pressure(states[i]),
        filmTemperature(
          states[i],
          Ts_fluid[i],
          Ts_film[i],
          Medium.massFraction(states[i]),
          x_film[i]),
        Medium.massFraction(states[i]));
    end if;
  end for;
  for i in 1:nHT loop
    xs[i] =noEvent(if vs[i] >= 0 then (if i == 1 then 0.5*dlengths[i] else sum(
      dlengths[1:i - 1]) + 0.5*dlengths[i]) else (if i == nHT then 0.5*dlengths[
      nHT] else sum(dlengths[i + 1:nHT]) + 0.5*dlengths[i]));
  end for;
  annotation (
    defaultComponentName="heatTransfer",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Bitmap(extent={{
              -124,-100},{124,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/HeatTransfer_alphas.jpg")}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the heat transfer models that a convection resistance such as <code>ConvectionMedia</code> selects.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The single phase correlations of this package use properties at the film temperature, the mean of wall and fluid temperature: <code>Res_film</code>, <code>Prs_film</code> and <code>mediums_film</code>. For a correlation made for properties of the bulk fluid, pass <code>Res</code>, <code>Prs</code> and <code>mediums</code> instead.</li>
<li>If the mean of wall and fluid temperature is on the other side of the saturation temperature than the fluid, the film stays liquid or vapor, like the fluid: its temperature is then up to 1.05 K on the fluid's side of saturation. Against a film at saturation the coefficient is too low, for water by up to 2 % at 70 bar, 5 % at 150 bar and 20 % at 200 bar. A mixture of liquid and vapor counts as vapor from a quality of 0.5, in <code>Alphas_TwoPhase_5Region</code> from the quality at which the change from boiling to vapor begins.</li>
<li>Near the critical pressure this limit fades out, for water between about 215 and 219 bar. While it fades out the properties of the film, and so the coefficient, still jump, at a wall temperature that rises or falls with the pressure. From there to the critical pressure the film takes the mean temperature, and the jump is where that passes saturation. This also holds for a start-up to supercritical pressure while it passes this range.</li>
<li><code>Modelica.Media.R134a</code> gives no state for a pressure and a temperature within 1 K of saturation: the film is then 1.001 K from it. Another medium with such a range stops the run there.</li>
</ul>
</html>"));
end PartialHeatTransfer;
