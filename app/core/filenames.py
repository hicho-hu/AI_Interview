import unicodedata


def normalized_filename(name):
    return unicodedata.normalize("NFKC", name).strip().casefold()
