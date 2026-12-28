import java

from Method base, Method derived,
     Javadoc baseDoc, Javadoc derivedDoc
where
    base.fromSource() and
    derived.fromSource() and

    derived.overrides+(base) and

    base.getReturnType().getName() != "void" and
    derived.getReturnType().getName() != "void" and

    baseDoc = base.getDoc().getJavadoc() and
    derivedDoc = derived.getDoc().getJavadoc() and

    exists(JavadocTag t |
        t = baseDoc.getAChild*() and
        t.getTagName() = "@return"
    ) and

    exists(JavadocTag t |
        t = derivedDoc.getAChild*() and
        t.getTagName() = "@return"
    ) and

    LLMQuery(
        source(baseDoc.getLocation().toString()),
        "\nThe @return documentation specifies an explicit ",
        "guarantee about the returned value, such as its ",
        "nullability, measurement unit, numeric range, ",
        "or representation."
    ) and

    (
        (
            base.getReturnType() instanceof RefType and
            derived.getReturnType() instanceof RefType and

            LLMQuery(
                source(baseDoc.getLocation().toString()),
                "\nThe @return documentation guarantees ",
                "that the returned value is non-null."
            ) and

            LLMQuery(
                source(derivedDoc.getLocation().toString()),
                "\nThe @return documentation explicitly ",
                "permits returning null."
            )
        )
        or
        (
            base.getReturnType().getName() =
                ["byte", "short", "int", "long",
                 "float", "double"] and

            LLMQuery(
                source(baseDoc.getLocation().toString()),
                "\nThe @return documentation specifies a ",
                "measurement unit for the returned value."
            ) and

            LLMQuery(
                "Overridden method documentation:\n",
                source(baseDoc.getLocation().toString()),
                "\nOverriding method documentation:\n",
                source(derivedDoc.getLocation().toString()),
                "\nThe two @return tags explicitly specify ",
                "different measurement units for the ",
                "same returned quantity."
            )
        )
        or
        (
            base.getReturnType().getName() =
                ["byte", "short", "int", "long",
                 "float", "double"] and

            LLMQuery(
                source(baseDoc.getLocation().toString()),
                "\nThe @return documentation specifies a ",
                "measurement unit for the returned value."
            ) and

            LLMQuery(
                "Overridden method documentation:\n",
                source(baseDoc.getLocation().toString()),
                "\nOverriding method documentation:\n",
                source(derivedDoc.getLocation().toString()),
                "\nThe @return tag of the overriding method ",
                "specifies a numeric representation of the ",
                "returned quantity that is incompatible with ",
                "the @return tag of the overridden method."
            )
        )
    )

select derived.getName(),
       base.getLocation(),
       derived.getLocation()
