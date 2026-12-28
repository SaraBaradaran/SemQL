import java


from Class c, Method eq, Method hash, Field f
where
    c.fromSource() and

    // Identify equals(Object).
    eq.getDeclaringType() = c and
    eq.hasName("equals") and
    eq.getNumberOfParameters() = 1 and
    eq.getParameter(0).getType().(RefType)
        .hasQualifiedName("java.lang", "Object") and
    eq.getReturnType().hasName("boolean") and
    not eq.isStatic() and

    // Identify hashCode().
    hash.getDeclaringType() = c and
    hash.hasName("hashCode") and
    hash.getNumberOfParameters() = 0 and
    hash.getReturnType().hasName("int") and
    not hash.isStatic() and

    // Both implementations must be available.
    eq.fromSource() and
    hash.fromSource() and
    exists(eq.getBody()) and
    exists(hash.getBody()) and

    // Identify an instance field directly read by
    // hashCode() but not directly accessed by equals().
    f.getDeclaringType() = c and
    not f.isStatic() and
    exists(FieldRead r |
        r.getEnclosingCallable() = hash and
        r.getField() = f
    ) and
    not exists(FieldAccess a |
        a.getEnclosingCallable() = eq and
        a.getField() = f
    ) and

    LLMQuery(
        "\nequals() implementation:\n",
        source(eq.getBody().getLocation().toString()),
        "\nTwo otherwise identical instances with different ",
        "values for the instance field [", f.getName(),
        "] can be considered equal by equals()."
    ) and

    LLMQuery(
        "\nhashCode() implementation:\n",
        source(hash.getBody().getLocation().toString()),
        "\nChanging the value of the instance field [",
        f.getName(),
        "] can change the hash code returned by hashCode()."
    ) and

    LLMQuery(
        "\nequals() implementation:\n",
        source(eq.getBody().getLocation().toString()),
        "\nhashCode() implementation:\n",
        source(hash.getBody().getLocation().toString()),
        "\nThere exist two instances with different values ",
        "for the instance field [", f.getName(),
        "] that are considered equal by equals() ",
        "but produce different hash codes."
    )

select c.getQualifiedName(), eq.getLocation(), hash.getLocation()
