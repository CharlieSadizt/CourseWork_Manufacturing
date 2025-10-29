package com.danillopatin.manufactoring;

import java.io.BufferedInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public class PgServerConnector {
	
	private static final String DEFAULT_ADDRESS = "jdbc:postgresql://localhost:5432/manufactiring";
	private static final String DEFAULT_USER = "postrges";
	private static final String DEFAULT_PASSWORD = "123456789";
	
	private PgServerConnector(){}
	
	private static Connection getConnection(String address, String uname, String password) {
		Connection currConnection = null;
		try {
			currConnection = DriverManager.getConnection(address, uname, password);
		} catch (SQLException sqle) {
			sqle.printStackTrace();
		}
		return currConnection;
	}
	
	public static Connection getDefaultConnection() {
		return getConnection(DEFAULT_ADDRESS, DEFAULT_USER, DEFAULT_PASSWORD);
	}
	
	public static Connection ofPropertiesFile(File f) {
		if (!f.exists()) {
			throw new IllegalArgumentException("File is not exist");
		}
		Properties props = new Properties();
		try (BufferedInputStream bis = new BufferedInputStream(new FileInputStream(f))){
			props.load(bis);
		} catch (IOException ioe) {
			ioe.printStackTrace();
		}
		if (props.containsKey("pg.address") && props.containsKey("pg.username") && props.containsKey("pg.password")) {
			return getConnection(props.getProperty("pg.address"), props.getProperty("pg.username"), props.getProperty("pg.password"));
		}
		return null;
	}
}
