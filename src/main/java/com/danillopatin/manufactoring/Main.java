package com.danillopatin.manufactoring;

import java.io.File;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class Main {

	public static void main(String[] args) {
		Connection conn = PgServerConnector.ofPropertiesFile(new File("connection.properties"));
		try {
			Statement stmt = conn.createStatement();
			ResultSet rs = stmt.executeQuery("SELECT 999");
			while (rs.next()) {
				System.out.println(rs.getInt(1));
			}
		} catch (SQLException sqle) {
			sqle.printStackTrace();
		}
	}
}
