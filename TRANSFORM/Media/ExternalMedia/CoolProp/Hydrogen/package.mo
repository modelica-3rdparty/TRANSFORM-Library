within TRANSFORM.Media.ExternalMedia.CoolProp;
package Hydrogen "Hydrogen | Two Phase | Cool Prop"
  //Surface tension from Mulero, A., Cachadiña, I. & Parra, M. I. Recommended Correlations for the Surface Tension of Common Fluids. Journal of Physical and Chemical Reference Data 41, 043105 (2012).
  extends ExternalMedia.Media.CoolPropMedium(
    mediumName = "Hydrogen",
    substanceNames = {"hydrogen|enable_SVDSBTL=1"},
    ThermoStates = Modelica.Media.Interfaces.Choices.IndependentVariables.ph,
    SpecificEnthalpy(start=2e5));

    redeclare replaceable function surfaceTension
    extends Modelica.Icons.Function;
    input SaturationProperties sat "saturation point";
    output Modelica.Units.SI.SurfaceTension sigma
      "Surface tension in SI units";
  protected
    constant Real s[3] = {-1.4165, 0.746383, 0.675625};
    constant Real n[3] = {0.63882, 0.659804, 0.619149};
    constant Real Tc=33.145;
      Real t = sat.Tsat/Tc;
    algorithm
    sigma := sum(s[i]*(1-t)^n[i] for i in 1:3);
    annotation (Inline=true);
    end surfaceTension;
  annotation (Documentation(info="<html>
<p>Normal hydrogen with liquid and vapor from the property program CoolProp. It needs the Modelica library ExternalMedia. The state variables are pressure and specific enthalpy. The surface tension is calculated here, from the equation of [Mulero2012] with a critical temperature of 33.145 K.</p>
<h4>References</h4>
<p>[Mulero2012] Mulero, A., Cachadi&ntilde;a, I. and Parra, M. I. <i>Recommended Correlations for the Surface Tension of Common Fluids</i>. J. Phys. Chem. Ref. Data 41, 043105, 2012.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/ExternalMedia/CoolProp/Hydrogen.html\">Helium-xenon mixture and gases of CoolProp</a> (web page).</p>
</html>"));
end Hydrogen;
