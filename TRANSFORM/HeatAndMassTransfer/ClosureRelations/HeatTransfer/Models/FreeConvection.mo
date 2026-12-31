within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models;
model FreeConvection "Free convection | Single phase | Plates, horizontal cylinder and sphere"
  extends TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.PartialSinglePhase;
  import TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.FreeConvection;
  import TRANSFORM.Types.FreeConvectionSurface;
  parameter FreeConvectionSurface surface=FreeConvectionSurface.Vertical
    "Shape and position of the surface, sets the meaning of dimension"
    annotation (Evaluate=true, Dialog(group="Free Convection"));
  input SI.Acceleration g_n=Modelica.Constants.g_n "Gravitational acceleration"
    annotation (Dialog(group="Inputs"));
  parameter SI.TemperatureDifference dT_small=0.01
    "Temperature difference below which the coefficient levels out"
    annotation (Dialog(tab="Advanced"));
  SI.RayleighNumber Ras[nHT] "Rayleigh number";
protected
  constant SI.CubicExpansionCoefficient beta_small=1e-6 "Expansion coefficient below which the coefficient levels out";
  SI.CubicExpansionCoefficient betas[nHT]=Medium.isobaricExpansionCoefficient(states_film) "Isobaric expansion coefficient, negative for cold water";
  SI.CubicExpansionCoefficient betas_abs[nHT]=sqrt(betas.^2 .+ beta_small^2) "Its size, not zero";
equation
  for i in 1:nHT loop
    // Not zero: a power of the temperature difference below 1 has an infinite slope there
    Ras[i] = Prs_film[i]*TRANSFORM.Utilities.CharacteristicNumbers.GrashofNumber_buoyancy(
      g_n,
      betas_abs[i],
      sqrt((Ts_wall[i] - Ts_fluid[i])^2 + dT_small^2),
      dimensions[i],
      mediums_film[i].d,
      mediums_film[i].mu);
    if surface == FreeConvectionSurface.Vertical then
      Nus[i] = FreeConvection.Nu_ChurchillChu_VerticalPlate(Ras[i], Prs_film[i]);
    elseif surface == FreeConvectionSurface.HorizontalCylinder then
      Nus[i] = FreeConvection.Nu_ChurchillChu_HorizontalCylinder(Ras[i], Prs_film[i]);
    elseif surface == FreeConvectionSurface.Sphere then
      Nus[i] = FreeConvection.Nu_Churchill_Sphere(Ras[i], Prs_film[i]);
    else
      Nus[i] = TRANSFORM.Math.spliceTanh(
        FreeConvection.Nu_RaithbyHollands_HorizontalPlate_Unstable(Ras[i], Prs_film[i]),
        FreeConvection.Nu_RaithbyHollands_HorizontalPlate_Stable(Ras[i], Prs_film[i]),
        // The lighter fluid rises: with a negative expansion coefficient the colder one
        (if surface == FreeConvectionSurface.HorizontalFacingUp then 1 else -1)*(Ts_wall[i] - Ts_fluid[i])*betas[i]/betas_abs[i],
        dT_small);
    end if;
    alphas[i] = Nus[i]*mediums_film[i].lambda/dimensions[i];
  end for;
  annotation (Documentation(info="<html>
<p>Average heat transfer coefficient between a surface and a fluid that moves only because the surface warms or cools it. Choose it in a convection resistance such as <code>ConvectionMedia</code> and set <code>surface</code> to the shape and position of the surface.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>dimension</code> of the resistance is the height of a vertical surface, the area over the perimeter of a horizontal one, and the diameter of a cylinder or sphere. Each segment counts as a surface of its own: do not divide one surface into segments.</li>
<li>For a horizontal surface the model takes the correlation that belongs to a lighter or a heavier fluid at the surface, and changes it when the temperature difference changes its sign.</li>
<li>The velocity has no effect. With a forced flow as well, use this model only while <code>Gr/Re^2</code> is much above 1.</li>
<li>The fluid is large compared with the layer that moves at the surface. For a narrow gap between two surfaces use <code>Resistances.Heat.GasLayer</code>.</li>
<li>Radiation is not in it. In a gas it often passes more heat than the convection.</li>
<li>The medium needs its isobaric expansion coefficient. A medium with a constant density has none and gives almost no convection.</li>
<li>Close to the temperature at which a fluid is heaviest, such as water at 4 &deg;C, the correlations do not hold.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html\">Free convection at surfaces and in gas layers</a> (web page).</p>
</html>"));
end FreeConvection;
