within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Data.Isotopes;
record Isotopes_TeIXeU
  "Te-135, I-135, Xe-135 and U-235 with thermal (2200 m/s) one-group cross-sections"
  // One spectrum throughout: the kinetics model takes the flux from the power and the U-235
  // fission cross-section and applies every other cross-section to that flux. U-235 at 0.0253 eV:
  // fission 587.3 b, capture 99.5 b (absorption 686.8 b), nu 2.43; Xe-135 absorption 2.6e6 b.
  // Production of Te-135 and Xe-135 is yield per fission times the fission cross-section.
  // These are textbook 2200 m/s values, not a particular core's spectrum-averaged one-group
  // cross-sections, which are usually lower; for a specific reactor, modify the record with that
  // core's effective values.
  // Energies per decay: ENDF/B-VIII.0, mean energies of electrons (near) and gamma rays (far), without the neutrinos
  extends PartialIsotopes(
    extraPropertiesNames={"te135","i135","xe135","u235"},
    SIZZZAAA= fill(0, nC),
    C_nominal=fill(1e26, nC),
    molarMass={0.1276,0.135918,0.13490723,0.23504393},
    actinideIndex = {4},
    lambdas={log(2)/19,log(2)/23760,log(2)/32760,0},
    sigmasA=1e-28*{0,0,2.6e6,686.8},
    w_c=fill(0,nC),
    sigmasF=1e-28*{587.3},
    w_f=1.6022e-13*{200},
    nus={2.43},
    w_near_decay=1.6022e-16*{2408,339,320,0},
    w_far_decay=1.6022e-16*{384,1578,248,0},
    l_lambdas_col={1,2},
    l_lambdas_count={0,1,1,0},
    l_lambdas={1.0*log(2)/19,1.0*log(2)/23760},
    f_sigmasA_col={4,4},
    f_sigmasA_count={1,0,1,0},
    f_sigmasA={0.061*587.3e-28,0.003*587.3e-28},
    transitionMT=fill(0,size(f_sigmasA_col,1)));
  annotation (defaultComponentName="data",
    Documentation(info="<html>
<p>Te-135, I-135, Xe-135 and U-235 for the kinetics models with a sparse matrix: xenon poisoning and burnup of U-235 with thermal neutrons.</p>
<ul>
<li>U-235: fission 587.3 b, absorption 686.8 b, 200 MeV and 2.43 neutrons per fission. Xe-135: absorption 2.6e6 b.</li>
<li>Atoms per fission: Te-135 0.061, Xe-135 0.003. I-135 comes from Te-135 only.</li>
<li>Half-lives: Te-135 19 s, I-135 6.6 h, Xe-135 9.1 h.</li>
<li>Energy per decay from ENDF/B-VIII.0. <code>w_near_decay</code>: mean energy of the electrons, 2408, 339 and 320 keV for Te-135, I-135 and Xe-135. <code>w_far_decay</code>: mean energy of the gamma rays, 384, 1578 and 248 keV. The energy of the neutrinos leaves the reactor and is not included.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The cross-sections are for neutrons of 2200 m/s. Averages over the spectrum of a real core are usually lower; put them into the record for a specific reactor.</li>
<li>The energy of a capture without fission, <code>w_c</code>, is zero.</li>
<li>Xe-135m, through which 16.5 % of the I-135 decays, is left out: I-135 goes straight to Xe-135, and the 527 keV that Xe-135m gives off are missing.</li>
</ul>
<h4>References</h4>
<p>[ENDF] Brown, D. A., et al. <i>ENDF/B-VIII.0: The 8th Major Release of the Nuclear Reaction Data Library</i>. Nuclear Data Sheets 148, 1, 2018.</p>
</html>"));
end Isotopes_TeIXeU;
