within TRANSFORM.Media.Fluids.FLiBe;
package ConstantPropertyLiquidFLiBe "FLiBe: Simple LiF-BeF2 medium (incompressible, constant data)"
  /*
Properties have been calculated based on a weighted average basis between T_min and T_max
*/
  constant Modelica.Media.Interfaces.Types.Basic.FluidConstants[1]
    simpleFLiBeConstants(
    each chemicalFormula="LiFBeF2",
    each structureFormula="LiFBeF2",
    each casRegistryNumber="9999-99-9",
    each iupacName="flibe",
    each molarMass=0.033);

  extends Modelica.Media.Interfaces.PartialSimpleMedium(
    mediumName="SimpleLiquidFLiBe",
    cp_const=2380,
    cv_const=1785,
    d_const=1948,
    eta_const=0.006,
    lambda_const=1.1059,
    a_const=3300,
    T_min=850,
    T_max=1050,
    T0=298.15,
    MM_const=0.033,
    fluidConstants=simpleFLiBeConstants);

  annotation (Documentation(info="<html>
<p>Liquid mixture of LiF and BeF2 with constant properties. The molar mass is that of a mixture of two moles of LiF and one mole of BeF2, per mole of the mixture.</p>
</html>"));
end ConstantPropertyLiquidFLiBe;
