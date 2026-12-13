"""The arcade shortcuts (docs/MELHORIAS_JOGABILIDADE_ARCADE_2026-12-10.md, section 4).

id -> (fighter, steps, options).  Step syntax in tools/combo_solver.py.
"""
SHORTCUTS = {
    "A01": ("kyo", "2B 2362A 236A:S"),
    "A02": ("kyo", "2364C 236A:S"),
    "A03": ("benimaru", "2364D 236A:S"),
    "A04": ("benimaru", "2B 2362B 236A:S"),
    "A05": ("daimon", "63214C 63214A:S"),
    "A06": ("terry", "3B 3A 3C:cn 32146A:S"),
    "A07": ("joe", "2B 2B 236A 63214A:S"),
    "A08": ("joe", "C 236B:cn 63214A:S"),
    "A09": ("ryo", "2B 2B 236A 236A:S"),
    "A10": ("robert", "C 236B:cn 63214A:S"),
    "A11": ("yuri", "2B 236A 63214B:S"),
    "A12": ("yuri", "2362C 214B:S"),
    "A13": ("yuri", "2B 236A 236A:S"),
    "A14": ("leona", "J/9/236D 63214C:S"),
    "A15": ("leona", "J236/98/D 63214C:S"),
    "A16": ("ralf", "2362C 214A:S"),
    "A17": ("clark", "63214C 63214A:S"),
    "A18": ("kensou", "2B 2362A 236A:S"),
    "A19": ("kensou", "236D 63214D:S"),
    "A20": ("chin", "2B 236B 236C:S"),
    "A21": ("chin", "2364C 236C:S"),
    "A22": ("chizuru", "2B 2142A 236A:S"),
    "A23": ("chizuru", "236D 236B:S"),
    "A24": ("mai", "2B 214A 41236B:S"),
    "A25": ("mai", "2142C 236B:S"),
    "A26": ("king", "214D 214B:S"),
    "A27": ("kim", "2B 2A 46B:S"),
    "A28": ("kim", "236C 2B:s 46B:S"),
    "A29": ("choi", "2B 2362A 214B:S"),
    "A30": ("yashiro", "2A 2362A 236A:S"),
    "A31": ("yashiro", "2A 632A 2146A:S"),
    "A32": ("shermie", "632146C 63214A:S"),
    "A33": ("yamazaki", "2A 2362A 236A:S"),
    "A34": ("mary", "2B 2362A 236B:S"),
    "A35": ("billy", "2B 236B 236A:S"),
    "A36": ("iori", "2B_ 2A 236A:cn !63214A:S"),
    "A37": ("iori", "C_ 236A:cn !63214A:S"),
    "A38": ("mature", "2B 2B 236A 236A:S"),
    "A39": ("takuma", "2B_ 2A 236A:cn !63214A:S"),
    "A40": ("takuma", "C_ 236A:cn !63214A:S"),
    "A41": ("heavyd", "2B 2B 2142A 236A:S"),
    "A42": ("lucky", "2B 2362B 236A:S"),
    "A43": ("rugal", "2B 2A_ 236B:cn !63214A:S"),
    "A44": ("shingo", "2364C 236A:S"),
    "A45": ("kyo", "214D 41236C:S"),
    # The lesson writes 2B | 214214C | 6C, but in MAME no C connects in a
    # combo after Kyo's 2B (linked or cancelled, guarding after the 2B):
    # the port plays C into the alternative Orochinagi command.
    "A46": ("kyo", "C 2142146C:S"),
    "A47": ("kyo", "j9D 2364C 236A:S"),
    "A48": ("terry", "2B 2362A 236B:S"),
    "A49": ("ralf", "2365C 214A:S"),
    "A50": ("kensou", "2365D 63214D:S"),
    "A51": ("chin", "B 236B 41236C:S"),
    "A52": ("clark", "j9D 63214C 63214A:S", "max"),
    "A53": ("joe", "2B 2B 2362A 236A:S"),
    "A54": ("ryo", "2B 2B 236A 63214A:S", "max"),
    "A55": ("chizuru", "2365D 236B:S"),
    # The lesson's MAX Hou'ou Kyaku (31 hits).  In the port the SDM is the
    # both-buttons version of a DM command (as for every fighter); one kick
    # in MAX is the DM with the MAX bonus.
    "A56": ("choi", "j9D 2B 2362A 214BD:S", "max"),
    "A57": ("choi", "2C 23663214B:S"),
    # Third lesson video (kof98-comandos-atalhos_3.mp4)
    "A58": ("yashiro", "2A 2A 632146A:S"),
    "A59": ("chris", "j9D C 6A:cn 41236D:s"),
    "A60": ("yamazaki", "2B 632142B 63214A:S"),
    "A61": ("mary", "2B 236B:cn 63214A:S"),
    "A62": ("heavyd", "2A 2A 2A 2362A 236A:S"),
    "A63": ("omegarugal", "2B 2A_ 236B:cn !63214A:S"),
    # V10 (kof98-comandos-atalhos_5.mp4 14:07, @francibergmendes): confirmed in
    # the video ("realmente funciona!") for every fighter whose super is two
    # quarter-circles forward.  Down+weak kick, the double quarter circle, then
    # the weak punch held: the crouching kick and the standing punch come out
    # and the super fires after them.  Demonstrated with Yuri.
    "A64": ("yuri", "2B 236236A_:S"),
    # V01 (kof98-comandos-atalhos_4.mp4 0:36) is NOT an entry: the video tests
    # "C, 236+B, back+A" and it does not work in KOF '98 -- the reduced
    # half-circle is a KOF '97 shortcut ("diagonal back, down, forward"), and
    # the streamer could not reproduce it in 2002 either.  It is a negative
    # case (docs section 4, N5), not a target.
}
