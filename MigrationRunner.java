import org.flywaydb.core.Flyway;

public class MigrationRunner {
    public static void runMigrations(String jdbcUrl, String username, String password) {
        Flyway flyway = Flyway.configure()
                .dataSource(jdbcUrl, username, password)
                .locations("classpath:db/migration")
                .load();
        flyway.migrate();
    }

    public static void main(String[] args) {
        runMigrations(
                "jdbc:postgresql://localhost:5432/School bus",
                "postgres",
                "your_password"
        );
    }
}
