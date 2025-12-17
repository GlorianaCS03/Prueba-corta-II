<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="dbHelper.DatabaseHelper" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Cálculo de Aguinaldo</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="container mt-5">
    <div class="card shadow">
        <div class="card-header bg-primary text-white">
            <h4 class="mb-0">Cálculo de Aguinaldo</h4>
        </div>
        <div class="card-body">

            <!-- FORMULARIO -->
            <form method="post" class="row g-3">
                <div class="col-md-6">
                    <label class="form-label">Empleado</label>
                    <select name="idEmpleado" class="form-select" required>
                        <option value="">Seleccione</option>
                        <%
                            try {
                                DatabaseHelper db = new DatabaseHelper();
                                Connection con = db.getConnection();
                                Statement st = con.createStatement();
                                ResultSet rs = st.executeQuery("SELECT id_empleado, nombre FROM empleados");
                                while (rs.next()) {
                        %>
                        <option value="<%=rs.getInt("id_empleado")%>">
                            <%=rs.getString("nombre")%>
                        </option>
                        <%
                                }
                                con.close();
                            } catch (Exception e) {
                        %>
                        <option>Error al cargar empleados</option>
                        <%
                            }
                        %>
                    </select>
                </div>

                <div class="col-md-6">
                    <label class="form-label">Año</label>
                    <input type="number" name="anio" class="form-control" required>
                </div>

                <div class="col-12 text-end">
                    <button type="submit" class="btn btn-success">Calcular Aguinaldo</button>
                </div>
            </form>

            <hr>

            <!-- PROCESAMIENTO Y RESULTADOS -->
            <%
                if (request.getMethod().equalsIgnoreCase("POST")) {
                    int idEmpleado = Integer.parseInt(request.getParameter("idEmpleado"));
                    int anio = Integer.parseInt(request.getParameter("anio"));

                    try {
                        DatabaseHelper db = new DatabaseHelper();
                        Connection con = db.getConnection();

                        PreparedStatement ps = con.prepareStatement(
                            "SELECT mes, monto FROM salarios WHERE id_empleado = ? AND anio = ?"
                        );
                        ps.setInt(1, idEmpleado);
                        ps.setInt(2, anio);
                        ResultSet rs = ps.executeQuery();

                        double suma = 0;
                        int contador = 0;
            %>

            <h5>Salarios registrados</h5>
            <table class="table table-bordered">
                <thead class="table-secondary">
                    <tr>
                        <th>Mes</th>
                        <th>Monto</th>
                    </tr>
                </thead>
                <tbody>
            <%
                        while (rs.next()) {
                            suma += rs.getDouble("monto");
                            contador++;
            %>
                    <tr>
                        <td><%=rs.getInt("mes")%></td>
                        <td>₡<%=rs.getDouble("monto")%></td>
                    </tr>
            <%
                        }
            %>
                </tbody>
            </table>

            <%
                        if (contador == 0) {
            %>
                <div class="alert alert-warning">
                    No existen salarios registrados para este empleado en el año seleccionado.
                </div>
            <%
                        } else {
                            double aguinaldo = suma / contador;
            %>
                <div class="alert alert-info">
                    <strong>Aguinaldo calculado:</strong>
                    ₡<%=String.format("%.2f", aguinaldo)%>
                </div>
            <%
                        }
                        con.close();
                    } catch (Exception e) {
            %>
                <div class="alert alert-danger">
                    Error al procesar la información.
                </div>
            <%
                    }
                }
            %>

        </div>
    </div>
</div>

</body>
</html>
