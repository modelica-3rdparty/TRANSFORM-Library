within TRANSFORM.Media.Fluids.PbLi;
package ConstantPropertyLiquidPbLi "PbLi: Simple liquid lead-lithium medium (incompressible, constant data)"
  /*
Properties have been calculated at 470C (743K)
*/
  constant Modelica.Media.Interfaces.Types.Basic.FluidConstants[1]
    simplePbLiConstants(
    each chemicalFormula="PbLi",
    each structureFormula="PbLi",
    each casRegistryNumber="9999-99-9",
    each iupacName="pbli",
    each molarMass=0.17316);

  extends Modelica.Media.Interfaces.PartialSimpleMedium(
    mediumName="SimpleLiquidPbLi",
    cp_const=188,
    cv_const=141,
    d_const=9637,
    eta_const=0.001231,
    lambda_const=16.4,
    a_const=1785,
    T_min=508,
    T_max=1000,
    T0=298.15,
    MM_const=0.17316,
    fluidConstants=simplePbLiConstants);

  annotation (Documentation(info="<html>
<p>Liquid lead-lithium (17 % lithium in atoms) with constant properties, taken at 743 K.</p>
<h4>Assumptions and limits</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Range of the source</th><th>Source</th></tr>
<tr><td>Thermal conductivity <code>1.95 + 0.0195*T</code></td><td>508 to 625 K, extrapolated here to 743 K</td><td>[Zinkle1998]</td></tr>
</table>
<h4>References</h4>
<p>[Zinkle1998] Zinkle, S. J. <i>Summary of Physical Properties for Lithium, Pb-17Li, and (LiF)n-BeF2 Coolants</i>. APEX Study Meeting, 1998.</p>
</html>"));
end ConstantPropertyLiquidPbLi;
