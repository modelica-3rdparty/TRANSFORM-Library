within TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts;
record fissionProducts_H3TeIXe_U235
  "H-3, Te-135, I-135 and Xe-135 of U-235 | Thermal"
  // Values taken from Chapter 6 of W. M. STACEY, Nuclear Reactor Physics, Wiley-VCH Verlag GmbH & Co. KGaA, Weinheim, Germany (2007); https://doi.org/10.1002/9783527611041.
  // Half-lives taken from most likely value from chart of the nuclides 17E
  // Energies per decay: ENDF/B-VIII.0, mean energies of electrons (near) and gamma rays (far), without the neutrinos
  extends PartialFissionProduct(
    extraPropertiesNames={"1-H-3","Te135","I135","Xe135"},
    fissionSourceNames={"U235"},
    fissionTypes={"thermal"},
    C_nominal=fill(1e14, nC),
    fissionYields={fissionYield_t[i, j] for k in 1:nT,j in 1:nFS,i in 1:nC},
    lambdas={1.782833500456991e-09,log(2)/19,log(2)/23760,log(2)/32760},
    w_near_decay=1.6022e-16*{5.682,2408,339,320},
    w_far_decay=1.6022e-16*{0,384,1578,248},
    sigmasA=1e-28*{0,0,0,2.6e6},
    parents=[[0,0,0,0]; [0,0,0,0]; [0,1,0,0]; [0,0,1,0]]);
  parameter Real[nC,nFS] fissionYield_t=transpose({
    {0.000108,0.061,0,0.003}})
      "Fission yield per thermal fission";
  annotation (defaultComponentName="data",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Fission products for the xenon poisoning of a reactor with thermal fission of U-235: tritium, Te-135, I-135 and Xe-135. Te-135 decays to I-135 and this to Xe-135, which absorbs neutrons. Tritium comes from fission in three parts.</p>
<ul>
<li>Atoms per fission: H-3 1.08e-4, Te-135 0.061, I-135 0 (all of it comes from Te-135), Xe-135 0.003.</li>
<li>Half-lives: H-3 12.3 years, Te-135 19 s, I-135 6.6 h, Xe-135 9.1 h.</li>
<li>Absorption cross-section of Xe-135: 2.6e6 b, for thermal neutrons.</li>
<li>Energy per decay from ENDF/B-VIII.0. <code>w_near_decay</code>: mean energy of the electrons, 2408, 339 and 320 keV for Te-135, I-135 and Xe-135 and 5.7 keV for H-3. <code>w_far_decay</code>: mean energy of the gamma rays, 384, 1578 and 248 keV, none for H-3. The energy of the neutrinos leaves the reactor and is not included.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>One fissile source, U-235, and thermal fission only.</li>
<li>Xe-135m, through which 16.5 % of the I-135 decays, is left out: I-135 goes straight to Xe-135, and the 527 keV that Xe-135m gives off are missing.</li>
</ul>
<h4>References</h4>
<p>[Stacey2007] Stacey, W. M. <i>Nuclear Reactor Physics</i>. Wiley-VCH, 2007, Chapter 6. Source of the yields and the cross-section, named in the code.</p>
<p>[ENDF] Brown, D. A., et al. <i>ENDF/B-VIII.0: The 8th Major Release of the Nuclear Reaction Data Library</i>. Nuclear Data Sheets 148, 1, 2018.</p>
</html>"));
end fissionProducts_H3TeIXe_U235;
