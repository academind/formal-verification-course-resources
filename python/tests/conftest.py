from hypothesis import settings

settings.register_profile("course", derandomize=True)
settings.load_profile("course")
