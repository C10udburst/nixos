# Fixed signing keys for every bundled extension. Injecting the key into
# manifest.json makes Chromium derive the extension ID from the key instead
# of the (churning) store path, so extension settings survive rebuilds.
# The ID is the first 32 hex chars of sha256 over the DER
# SubjectPublicKeyInfo, mapped 0-9a-f → a-p.
{
  # Toolbar-pinned extensions (seeded into extensions.pinned_extensions).
  pinned = [
    "uBlock"
    "violentmonkey"
    "bwLite"
  ];

  uBlock = {
    key = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAzS0KCXsbQnO6Jairi0z4/xortPQrv2mOsRFT/IkaZ/5n1mvRp4QoYst8Cq56LxXDyYuJ3VgiyewSbWsfcwDzUGPyED8pZXHZmM9xG5ucDb2DOjsWlGFONDrF60ubrQbe67RKnmT5oEyV/zj/cZT6PB+spoeiJ5kzO11EMtXh5VcE8kt5a560tVkCYSVd2Kfpr/skw4819AOguvrW8YXGitgjv21o5rONwNaJhR4aVK0f9ohQdiroFTMAzgiXhS7sT7llrmDb0Anc0HyLLwYwcbZ2IHoHiuxqZ3JfIdM87X+H9F6YC8LZTv24MexW57AWbhuMrnBI1rTr3Johr9XHywIDAQAB";
    id = "nbcmkipichojbekcjiohpldpfmdjlkoo";
  };
  violentmonkey = {
    key = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAoaH/1xlIk4/Hp50S0sGyuV4C2fx+oYABAoujDMeLvisNhhsb2eC7QrOL0Q0ElC0I2knZ1mLEFwijZi3R+tpN5yaGpMzyw5oCkWtDWnjSBJ+NC5D6s4n3ALNQ7eWxCnyIV1evORjjr55LF4cQyoLz85zOSMfAdKvZ9nIqz4wjGm74qKL+HcugDspR7QJtZwpfYi0B3lUCf8TeKsjBtp2sx4ZYwL26OdcB4hiRYzSZWVlJBZ14UO190wuYiZrVaHlVZ2X0RfQdiM7gi603PTpASBZKL7yEdsj9h85grKWbn59G2IGW0J2i2np7QVNycEvDjPiiKco0CC+q7lq2PP8DQQIDAQAB";
    id = "jdknnmlifmjmdbcdjkhmcbhfjnaolllb";
  };
  # bw-lite ships its own signing key in manifest.json; this is just the
  # ID derived from it, for the toolbar-pinned preferences seed.
  bwLite = {
    id = "edggmjogcnhnppgfidekhhdjpdjcpdmk";
  };
  sponsorblock = {
    key = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAvBFH1K4CxKMI4Ag5m+pSdZ/wtMwQFp2s6nkrqzVoQkbSjE98Pp9/Nsd2/tnwKflZCvFOXVVVNpQkdB+AtROZYz5FbQMV21fHSmxOX51KKah/23yAtKUUp3W6q6oSu/gbjX1thaZEVCMHnaU1zZaMnXopHhGI0PAGdng0DscqEbrzHSjdonDxC/fxy6VcmQy/qomGFu7GgSobUAmhnAlu3nRj6+6UthZTcFnzVT88w+GH07t0zNC0aPEoVsv8P7OFdHukDp7pWhJ9J5PZtQOmms9KxDfbBMSTBczlECg0Jur8Q2uyMvwGSrRLa2KRMINf9O0ARZJH2yiY0Q8L629kzQIDAQAB";
    id = "afoihkgfbchdikolacengmhkjddpiogk";
  };
  deArrow = {
    key = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAv1aAC9MEzFTiLFJWKZb4gmuUR3bi/EghVzBKc1mwcu7JxgaXB2aRzRoCyTtSTPu8rwmEdhg9AHi09JsqjYcGU1CP5IniFRaqKuNryfIyT6mNPJFQot237lHMRmgxa2MIfTkyINmN/GlZRdppqdJk9s0YKchrKl+orVVBrFoNiKFXssaRodA0mLwFe8gRPVvTrc6PAHPAOpdgeXktbscflhfD5Hrqym+jrKU1nHhpCJEEK0FPhJzq4dUj3KIM9w69wbHZlDXwwg1hkCTD0BuO0GbFhjSsyzIrs10lYG9+nYSDU4nMfxlkTQA0WPOcC2UuT81o3vhYPyCHTV1Le6Rw/wIDAQAB";
    id = "icndofflneomlimcananfbpgjdcpjkdf";
  };
  thingport = {
    key = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA0sVyzXT4E9mD3DAduSoG2QseGr6G7Uy46Egi0ZNI/ydJGvgI7MZTstkGx6KMCvWW9spwZYz4zeqKNj+OC7bQcVJ8L95Unm6pErJNFiPs2GTBZ56yiJgBuVHrNwPJ1/I9UIfbeIp4/ATbdPHNeVBscfQtOYnEPWuXy9JaDdIG0/pX50iNQDxxRTBd7FEaY67JVM6OzLAy8oraeoZkwN/FD96bnQlGXFYaC7dIgMZgdPGajMfS/UlJLEftn21v9PM1yj8gN0V9fkB96LExP7KQQm/FRvqRmmOgItZsfDombA5Lcwg8V1lvGlHoMpoTDcL82KgYV2cbn1yoxvrkLnQGhQIDAQAB";
    id = "opofdpnlgmgaoacfgmfhipfcbcbdafke";
  };
  fastforward = {
    key = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAs+s1mGV4PLppqpyFMU+H+wZBlflpOH1lNnYDORjYRZD3d6tugl4xfcMSmh5fVWGB471r616FRI+04YYZ4EZNYMEYRj2PQnqnfNZqYAjwXlQaKdfSjfM+YxijJWEMP5nsmNg57AVD1DOaWwBKGLz831pWtP2FKH4ICqS0IWF0mEIZYOsQPl1VrU7wUlt3elhVjwC/VtWffulz8wae/Vpe3sv7xHqmrwMHE5U3wAQ3K2DfDU3LGAy3A25I1SHu1j7DKlHTm/HRuJjw21ppLcpv3ndu2QK2I4ajJWStyAeWUXSU/RWixEs2mvftsg97FHG7rdACdLLJyzg1XRr0TKZJGwIDAQAB";
    id = "ombdfglcchakdkollfbpokpanfnlmgpm";
  };
  consentOmatic = {
    key = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAoRHwpQ672FPMhG55kB/tUIdQlkvWd+elhOgDH9MX9zwzahlpR/glu0s35Kjh5S5CzLKt4qh3a62g1BYAS5MIdUUO+dd0CvPqvSqfJ0iM8HyqPCOPHDJ63VNuYdomk9qShLIu+MyoT1/aXHsVqTBZ4JUY+n/ZNf26GbT6F3vMmU8ggAymy5DxJdO+T5JsrQ5F2rEY0UL2TfNB2kKmP+B4heEfJdkXX8yxriKh64kyxT3fwSwDPWrnoUP2sNICbvtKa7z7509vjm0tN0sQZNgOHYrDg/EhzTpbnaIuzHlcd9H9i9oQPqYV4wAchuQ6MteU1rQ1vGSxmU0XU7CYfJ6uBwIDAQAB";
    id = "ohdginhkneohadddlihjiioclfhnkpde";
  };
  opfsExplorer = {
    key = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEApk53lFwd17O1EsF+pVy76qGI1guxZsHcc7xev2IbxMFw92g2EC8jc7nixhU3UklvG18jjmqkOKTyfnfdVhlp/3f9EVy3+SVCa9KQ2bgjD0mX+y/lNkhgoe2O/GR89nZp9yrMsC9nfg6wP+7HOTV4XetNaX9k2WtR5Jf1fhkQjyPgdCb6jt4MSOpMg99MEz1TGYLoHiavDrp7hlWeNR1I1lKQG+QEPoIlDqWEs7Vz0xijNYlHhyKOBDeYzdTqhw9dn3/njF823MBRsOAh51CQtVZDORjEGGfZLdM9YxyHSM+Jucjy2n0B+a8oa/rn0A3vyGIyHMBqrl/VR41TNYrsDwIDAQAB";
    id = "fnnjfdcblenfgjmifkkbhjbchkbfimlb";
  };
  refinedGithub = {
    key = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAne3xWDmr12cYzhk1FZBHbLCmjZLDwuDFwaSp3p1NpsrCvK/LbHNWb93CIuLnHNBC+iffLLYY7DxMQNKOvTCAYRVqOul7nNvBwTgraijWwzQ5FiBnkH/bY4X8gHXC5gCBiYlI8H4LJWuelCOoPlN7WNsuhQyT24miz2NRIWQjjzlWWP9KfONi+4vK5ciht7r2AXS80DpNt6PNmhoyYO3bebZdaN9xYdKSaZBf87KdpC3qs/0huATtKrUIUsrQ3nkN/51oaIMTdoWAxJSVkywy7veiYWG+tstlQDfVmpvCQ1A9mZHyfqhlH0xeGdzLO9Hk3Cwhy4bHq/MLVDELaeqk4QIDAQAB";
    id = "lmgdjjppgcppkccjlkniapfplhicamgc";
  };
}
